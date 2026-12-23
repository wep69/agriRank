#' @export
agri_np_derivative_bootstrap <- function(object, predictor=NULL, n=100L, fixed=list(), h=NULL,
                                          B=1999L, level=.95, seed=1, cluster=NULL,
                                          simultaneous=TRUE, parallel=FALSE, min_valid=.8,
                                          keep_replicates=FALSE) {
  if (!inherits(object,"agri_np_reg_fit") || length(object$integer_support))
    .agri_stop("A continuous regression fit is required; use finite differences for integer support.")
  if (!identical(object$spatial %||% "none","none")) .agri_stop("Spatial dependence requires a dedicated bootstrap.")
  predictor <- predictor %||% object$primary_predictor
  grid <- .np_prediction_grid(object,predictor=predictor,n=n,fixed=fixed)
  x <- grid[[predictor]]
  if(!is.numeric(x) || length(x)<2L || any(!is.finite(x)) || diff(range(x))<=0) .agri_stop("Nondegenerate numeric gradient required.")
  if(is.null(h)) h <- diff(range(x))/1000
  if(!is.numeric(h) || length(h)!=1L || !is.finite(h) || h<=0) .agri_stop("Positive finite step required.")
  gp <- gm <- grid; gp[[predictor]] <- pmin(x+h,max(x)); gm[[predictor]] <- pmax(x-h,min(x))
  den <- gp[[predictor]]-gm[[predictor]]
  if(any(den<=0)) .agri_stop("Step is too small at machine precision.")
  cl <- cluster %||% object$block
  bt <- agri_np_bootstrap(object,newdata=rbind(gp,gm),B=B,level=level,seed=seed,
    cluster=cl,keep_replicates=TRUE,parallel=parallel,min_valid=min_valid)
  i <- seq_along(x); j <- i+length(x); all <- attr(bt,"replicates")
  draws <- (all[i,,drop=FALSE]-all[j,,drop=FALSE])/den
  good <- colSums(!is.finite(draws))==0L
  point <- (bt$fit[i]-bt$fit[j])/den
  ci <- .agri_boot_ci(point,draws[,good,drop=FALSE],level,"percentile")
  band <- if(isTRUE(simultaneous)) .agri_fixed_max_band(point,draws[,good,drop=FALSE],level) else ci
  ans <- list(table=cbind(grid,derivative=point,lower=band$lower,upper=band$upper,SE=ci$se,bias=ci$bias),
    diagnostics=attr(bt,"diagnostics"),bootstrap_summary=attr(bt,"bootstrap_summary"),
    method=if(isTRUE(simultaneous)) "simultaneous finite-difference band" else "pointwise finite-difference interval",
    step=h,inference_status="exploratory; conditional on fitted smoother and fixed grid")
  if(isTRUE(keep_replicates)) ans$replicates <- draws
  ans
}
