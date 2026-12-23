#' Pointwise bootstrap intervals for externally supplied replicate statistics
#'
#' The caller must establish the resampling design and regularity of the
#' estimand. Rows are targets and columns are joint replicates, in the same
#' order as point. BCa requires complete delete-one estimates from independent,
#' exchangeable sampling units (rows or whole clusters); stratified or complex
#' designs require a separate influence-function adapter. Studentized intervals
#' require positive compatible standard errors for the observed and resampled
#' targets. No automatic substitution of a different interval is made.
#' @export
agri_boot_interval <- function(point, draws, level = .95,
                               method = c("percentile", "basic", "normal", "bca", "studentized"),
                               jackknife = NULL, se = NULL, replicate_se = NULL,
                               min_valid = .8) {
  method <- match.arg(method)
  if (!is.numeric(point) || !length(point) || any(!is.finite(point)) ||
      !is.matrix(draws) || !is.numeric(draws) || nrow(draws) != length(point))
    .agri_stop("Expected finite point estimates and a numeric target-by-replicate matrix.")
  B <- ncol(draws); p <- length(point)
  .agri_boot_validate(B, level, min_valid)
  valid <- colSums(!is.finite(draws)) == 0L
  if (method == "studentized") {
    if (!is.numeric(se) || length(se) != p || any(!is.finite(se) | se <= 0) ||
        !is.matrix(replicate_se) || !is.numeric(replicate_se) || !identical(dim(replicate_se), dim(draws)))
      .agri_stop("Studentized intervals require positive observed SE and an aligned replicate SE matrix.")
    valid <- valid & colSums(!is.finite(replicate_se) | replicate_se <= 0) == 0L
  }
  n <- sum(valid)
  if (n < 2L || (!is.null(min_valid) && n/B < min_valid)) .agri_stop("Too few jointly valid bootstrap replicates (min_valid).")
  if (n < B) .agri_warn("Intervals are conditional on jointly valid bootstrap replicates.")
  if (n < 999L) .agri_warn("Fewer than 999 valid replicates; assess Monte Carlo stability.")
  good <- draws[,valid,drop=FALSE]
  classical <- .agri_boot_ci(point, good, level, "percentile")
  lower <- upper <- acceleration <- z0 <- rep(NA_real_, p)
  alpha <- (1-level)/2
  if (method %in% c("percentile", "basic", "normal")) {
    ci <- .agri_boot_ci(point, good, level, method)
    lower <- ci$lower; upper <- ci$upper
  } else if (method == "bca") {
    if (!is.matrix(jackknife) || !is.numeric(jackknife) || nrow(jackknife) != p ||
        ncol(jackknife) < 3L || any(!is.finite(jackknife)))
      .agri_stop("BCa requires at least three complete, aligned delete-one unit estimates per target.")
    for (j in seq_len(p)) {
      # Strict-less convention as in boot.ci; no clipping of extreme bias.
      prop <- mean(good[j,] < point[j])
      if (prop <= 0 || prop >= 1) .agri_stop("BCa bias correction is undefined at a boundary.")
      z0[j] <- stats::qnorm(prop)
      u <- mean(jackknife[j,])-jackknife[j,]
      scale <- max(abs(u))
      if (!is.finite(scale) || scale <= 0) .agri_stop("BCa acceleration is undefined for a degenerate jackknife.")
      u <- u/scale
      acceleration[j] <- sum(u^3)/(6*sum(u^2)^1.5)
      z <- z0[j]+stats::qnorm(c(alpha,1-alpha))
      den <- 1-acceleration[j]*z
      if (any(!is.finite(den) | den <= 0)) .agri_stop("BCa adjustment crosses a pole.")
      probs <- stats::pnorm(z0[j]+z/den)
      if (any(!is.finite(probs)) || probs[1] >= probs[2] ||
          probs[1] < 1/(n+1) || probs[2] > n/(n+1))
        .agri_stop("BCa adjusted tails are unresolved at this bootstrap budget.")
      q <- stats::quantile(good[j,], probs, names=FALSE, type=7)
      lower[j] <- q[1]; upper[j] <- q[2]
    }
  } else {
    tstar <- (good-point)/replicate_se[,valid,drop=FALSE]
    if (any(!is.finite(tstar))) .agri_stop("Non-finite studentized pivots.")
    q <- t(apply(tstar,1L,stats::quantile,probs=c(alpha,1-alpha),names=FALSE,type=7))
    lower <- point-se*q[,2L]; upper <- point-se*q[,1L]
  }
  if (any(!is.finite(c(lower,upper))) || any(lower>upper)) .agri_stop("Invalid bootstrap interval limits.")
  out <- data.frame(target = if (is.null(names(point))) seq_len(p) else names(point),
    estimate = as.numeric(point), lower = lower, upper = upper,
    bootstrap_se = classical$se, bootstrap_bias = classical$bias,
    method = method, level = level, B_requested = B, B_valid = n,
    acceleration = acceleration, bias_correction = z0, stringsAsFactors = FALSE)
  attr(out,"valid_replicates") <- which(valid)
  attr(out,"quantile_type") <- 7L
  attr(out,"inference_scope") <- "pointwise; design and estimand validity must be established by caller"
  out
}
