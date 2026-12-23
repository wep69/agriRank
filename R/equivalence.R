# Approximate inference for a probability-of-superiority margin. The centered
# effect is P(T>R)+.5 P(T=R)-.5; paired comparisons target within-block signs.
.superiority_uncertainty <- function(treatment, reference, paired=FALSE) {
  if (paired) {
    n <- length(treatment)
    if (n != length(reference) || n < 5L) return(c(estimate=NA,SE=NA,df=NA))
    z <- as.numeric(treatment>reference)+.5*(treatment==reference)
    return(c(estimate=mean(z)-.5,SE=stats::sd(z)/sqrt(n),df=n-1))
  }
  n <- length(treatment); m <- length(reference)
  if (min(n,m)<5L) return(c(estimate=NA,SE=NA,df=NA))
  # Rank placements avoid allocating an n by m matrix.
  pooled <- rank(c(treatment,reference),ties.method="average")
  u <- (pooled[seq_len(n)]-rank(treatment,ties.method="average"))/m
  v <- 1-(pooled[n+seq_len(m)]-rank(reference,ties.method="average"))/n
  a <- stats::var(u)/n; b <- stats::var(v)/m
  df <- if (a+b>0) (a+b)^2/(a^2/(n-1)+b^2/(m-1)) else NA_real_
  c(estimate=mean(u)-.5,SE=sqrt(a+b),df=df)
}

#' Equivalence and directional noninferiority on a superiority scale
#' @export
agri_equivalence <- function(x, reference, lower=NULL, upper=NULL, factor=NULL,
                             by=NULL, type=c("equivalence","noninferiority","nonsuperiority"),
                             alpha=.05, adjust="holm") {
  if (!inherits(x,"agri_rank_fit")) .agri_stop("`x` must be an agri_rank_fit.")
  .pairwise_generic_guard(x); .inference_probability(alpha,"alpha")
  if (alpha>=.5) .agri_stop("`alpha` must be below .5 for these margin tests.")
  type <- match.arg(type)
  valid_margin <- function(z) is.numeric(z) && length(z)==1L && is.finite(z) && abs(z)<.5
  if (type!="nonsuperiority" && !valid_margin(lower)) .agri_stop("A prespecified lower margin strictly between -.5 and .5 is required.")
  if (type!="noninferiority" && !valid_margin(upper)) .agri_stop("A prespecified upper margin strictly between -.5 and .5 is required.")
  if (type=="equivalence" && lower>=upper) .agri_stop("Lower margin must precede upper margin.")
  if (type=="noninferiority" && !is.null(upper) || type=="nonsuperiority" && !is.null(lower))
    .agri_stop("Supply only the margin relevant to the requested directional hypothesis.")
  if (!is.character(reference) || length(reference)!=1L || is.na(reference)) .agri_stop("Supply one explicit reference treatment level.")
  d <- x$design; vars <- d$predictors; dat <- d$data; y <- x$response
  spec <- .pairwise_spec(vars,by,factor)
  if (length(spec$compare)!=1L) .agri_stop("Select one comparison factor; all other factors must condition the comparison.")
  if (!length(d$block) && length(d$id) && anyDuplicated(.interaction_key(dat,d$id)))
    .agri_stop("Independent comparisons require unique experimental units.")
  grid <- .inference_grid(dat,vars)
  factor <- spec$compare; grp <- as.character(dat[[factor]])
  if (!reference %in% grp) .agri_stop("Reference treatment is absent.")
  stratum <- .interaction_key(dat,spec$by)
  if (length(d$block) && anyNA(dat[[d$block]])) .agri_stop("Missing block identifiers.")
  rows <- list(); paired <- length(d$block)==1L
  for (s in levels(stratum)) {
    in_s <- stratum==s
    for (g in setdiff(unique(grp[in_s]),reference)) {
      i <- which(in_s & grp==g); j <- which(in_s & grp==reference)
      a <- dat[[y]][i]; b <- dat[[y]][j]
      if (paired) {
        bi <- as.character(dat[[d$block]][i]); bj <- as.character(dat[[d$block]][j])
        if (anyDuplicated(bi) || anyDuplicated(bj) || !setequal(bi,bj) ||
            !setequal(bi,as.character(dat[[d$block]][in_s])) || any(!is.finite(c(a,b))))
          .agri_stop("Margin tests require complete, unreplicated paired blocks with finite responses.")
        b <- b[match(bi,bj)]
      } else { a <- a[is.finite(a)]; b <- b[is.finite(b)] }
      z <- .superiority_uncertainty(a,b,paired)
      e <- unname(z["estimate"]); se <- unname(z["SE"]); df <- unname(z["df"])
      ok <- all(is.finite(c(e,se,df))) && se>0 && df>0
      pl <- pu <- p <- lo <- hi <- NA_real_
      if (ok) {
        if (type!="nonsuperiority") pl <- stats::pt((e-lower)/se,df,lower.tail=FALSE)
        if (type!="noninferiority") pu <- stats::pt((e-upper)/se,df)
        p <- switch(type,equivalence=max(pl,pu),noninferiority=pl,nonsuperiority=pu)
        q <- stats::qt(1-alpha,df); lo <- max(-.5,e-q*se); hi <- min(.5,e+q*se)
      }
      rows[[length(rows)+1L]] <- data.frame(stratum=s,comparison_factor=factor,treatment=g,reference=reference,
        estimate=e,SE=se,df=df,n_treatment=length(a),n_reference=length(b),
        margin_lower=if (is.null(lower)) NA_real_ else lower,margin_upper=if (is.null(upper)) NA_real_ else upper,
        lower=lo,upper=hi,ci_level=1-2*alpha,ci_method="pointwise unadjusted t approximation",
        p_lower=pl,p_upper=pu,p_value=p,type=type,estimand=if (paired) "within-block superiority minus 0.5" else "independent stochastic superiority minus 0.5",
        status=if (ok) "exploratory; calibration pending" else "insufficient units or zero/undefined variance",stringsAsFactors=FALSE)
    }
  }
  if (!length(rows)) .agri_stop("No reference comparisons requested.")
  ans <- do.call(rbind,rows); ans$p_adjusted <- .inference_adjust(ans$p_value,adjust)
  ans$adjustment <- adjust; ans$adjustment_scope <- "all reference comparisons across strata"
  ans$decision <- ifelse(!is.finite(ans$p_adjusted),"not estimable",ifelse(ans$p_adjusted<=alpha,paste("exploratory evidence of",type),"inconclusive"))
  if (any(pmin(ans$n_treatment,ans$n_reference)<20L)) .agri_warn("Small sample: superiority-margin approximations need particular caution.")
  .agri_warn("Superiority-margin inference is exploratory until calibrated; margins are on the probability scale, not yield or other raw units.")
  ans
}
