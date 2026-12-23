#' @export
agri_np_optimum_set <- function(object, newdata, objective=c("max","min"),
                                price_ratio=NULL, cost_predictor=NULL,
                                B=1999L, level=.95, seed=1, cluster=NULL,
                                parallel=FALSE, min_valid=.8, keep_replicates=FALSE) {
  objective <- match.arg(objective)
  if (!inherits(object,"agri_np_reg_fit") || !is.data.frame(newdata) || nrow(newdata)<2L || anyDuplicated(newdata))
    .agri_stop("Supply a fitted regression and at least two distinct candidate rows.")
  if (!identical(object$spatial %||% "none","none")) .agri_stop("Spatial dependence requires a dedicated bootstrap.")
  if(length(object$integer_support) && (!object$integer_predictor %in% names(newdata) ||
      anyNA(newdata[[object$integer_predictor]]) || !all(newdata[[object$integer_predictor]] %in% object$integer_support)))
    .agri_stop("Candidates must belong to the original integer support.")
  cost <- rep(0,nrow(newdata))
  if(!is.null(price_ratio)) {
    if(objective!="max" || !is.numeric(price_ratio) || length(price_ratio)!=1L || !is.finite(price_ratio) || price_ratio<0 ||
       !is.character(cost_predictor) || length(cost_predictor)!=1L || !cost_predictor %in% names(newdata) ||
       !is.numeric(newdata[[cost_predictor]]) || any(!is.finite(newdata[[cost_predictor]]))) .agri_stop("Economic optimization needs a nonnegative price ratio, numeric cost predictor and maximization.")
    cost <- price_ratio*newdata[[cost_predictor]]
    if(any(!is.finite(cost))) .agri_stop("Nonfinite cost.")
  } else if(!is.null(cost_predictor)) .agri_stop("Supply a price ratio for the cost predictor.")
  cl <- cluster %||% object$block
  bt <- agri_np_bootstrap(object,newdata=newdata,B=B,level=level,seed=seed,cluster=cl,
    band="simultaneous",parallel=parallel,min_valid=min_valid,keep_replicates=TRUE)
  point <- bt$fit-cost; lo <- bt$lower-cost; hi <- bt$upper-cost
  # If the entire band covers the curve, every true grid maximizer is retained.
  candidate <- if(objective=="max") hi>=max(lo) else lo<=min(hi)
  best <- if(objective=="max") max(point) else min(point)
  tol <- sqrt(.Machine$double.eps)*max(1,abs(best))
  draw <- attr(bt,"replicates")-cost
  valid <- colSums(!is.finite(draw))==0L
  mass <- rowMeans(vapply(which(valid),function(b) {
    z <- draw[,b]; mx <- if(objective=="max") max(z) else min(z)
    k <- abs(z-mx)<=sqrt(.Machine$double.eps)*max(1,abs(mx)); as.numeric(k)/sum(k)
  },numeric(nrow(newdata))))
  ans <- list(table=cbind(newdata,utility=point,lower=lo,upper=hi,point_optimal=abs(point-best)<=tol,
                         candidate=candidate,bootstrap_frequency=mass),
    diagnostics=attr(bt,"diagnostics"),bootstrap_summary=attr(bt,"bootstrap_summary"),
    objective=objective,price_ratio=price_ratio,level=level,
    inference_status="Candidate set by simultaneous band inversion on fixed grid; coverage depends on band validity. Frequencies are descriptive.")
  if(isTRUE(keep_replicates)) ans$replicates <- draw
  ans
}
