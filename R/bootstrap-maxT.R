# Joint maximum statistics: fixed bootstrap SE is distinct from a
# replicate-studentized null pivot. Calibration depends on the design.
.agri_maxT_summary <- function(point, se, pivots, level = .95,
                               correction = TRUE, quantile_type = 8L,
                               min_valid = .8, null = NULL) {
  if (!is.numeric(point) || !length(point) || any(!is.finite(point)) ||
      !is.numeric(se) || length(se) != length(point) || any(!is.finite(se) | se <= 0) ||
      !is.matrix(pivots) || !is.numeric(pivots) || nrow(pivots) != length(point))
    .agri_stop("Max-T requires aligned finite estimates, positive SE and a target-by-replicate pivot matrix.")
  B <- ncol(pivots); .agri_boot_validate(B, level, min_valid)
  valid <- colSums(!is.finite(pivots)) == 0L; n <- sum(valid)
  if (n < 2L || (!is.null(min_valid) && n/B < min_valid))
    .agri_stop("Too few jointly valid maximum-statistic replicates.")
  if (n < B) .agri_warn("Maximum-statistic inference is conditional on jointly valid replicates.")
  good <- abs(pivots[,valid,drop=FALSE]); mx <- apply(good,2L,max)
  crit <- as.numeric(stats::quantile(mx, level, names=FALSE,type=quantile_type))
  ans <- list(lower=point-crit*se, upper=point+crit*se, critical=crit,
              B_requested=B, B_valid=n, valid=valid, se=se, maxima=mx)
  if (!is.null(null)) {
    if (!is.numeric(null) || length(null) != length(point) || any(!is.finite(null)))
      .agri_stop("Null values must match the targets.")
    obs <- abs((point-null)/se)
    ans$p_value <- vapply(seq_along(obs),function(j) .mc_p(good[j,],obs[j],correction),numeric(1))
    ans$p_adjusted <- vapply(obs,function(v) .mc_p(mx,v,correction),numeric(1))
    ans$mc_se <- sqrt(ans$p_adjusted*(1-ans$p_adjusted)/n)
  }
  ans
}

.agri_fixed_max_band <- function(point, draws, level=.95, null=NULL) {
  ci <- .agri_boot_ci(point,draws,level,"percentile")
  se <- ci$se; active <- se>0
  if (any(!active & abs(rowMeans(draws)-point)>sqrt(.Machine$double.eps)*pmax(1,abs(point))))
    .agri_stop("A zero-variance bootstrap coordinate is displaced from the original target.")
  if (!is.null(null) && any(!active)) .agri_stop("Maximum-statistic tests require positive bootstrap SE for every contrast.")
  ans <- list(lower=point,upper=point,se=se,critical=0,B_requested=ncol(draws),B_valid=ncol(draws))
  if (any(active)) {
    z <- (draws[active,,drop=FALSE]-point[active])/se[active]
    a <- .agri_maxT_summary(point[active],se[active],z,level,
         quantile_type=7L,null=if (is.null(null)) NULL else null[active])
    ans$lower[active] <- a$lower; ans$upper[active] <- a$upper; ans$critical <- a$critical
    if (!is.null(null)) { ans$p_value <- a$p_value; ans$p_adjusted <- a$p_adjusted; ans$mc_se <- a$mc_se }
  }
  ans
}
