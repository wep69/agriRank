# Convex-hull membership for a two-dimensional experimental design. Normalize
# each axis before evaluating edge signs to avoid unit-dependent tolerances.
.agri_surface_hull <- function(observed,grid) {
  observed <- as.matrix(observed); grid <- as.matrix(grid)
  lo <- apply(observed,2L,min); span <- apply(observed,2L,max)-lo
  if(any(!is.finite(span)|span<=0)) .agri_stop("Both surface axes must vary.")
  normalize <- function(m) sweep(sweep(m,2L,lo,"-"),2L,span,"/")
  x <- normalize(observed); g <- normalize(grid)
  h <- grDevices::chull(x); if(length(h)<3L) .agri_stop("Surface design is collinear; a two-dimensional hull is not estimable.")
  polygon <- x[c(h,h[1L]),,drop=FALSE]
  cross <- vapply(seq_along(h),function(i) {
    a <- polygon[i,]; b <- polygon[i+1L,]-a
    b[1L]*(g[,2L]-a[2L])-b[2L]*(g[,1L]-a[1L])
  },numeric(nrow(g)))
  cross <- matrix(cross,nrow=nrow(g),ncol=length(h))
  rowSums(cross>=-1e-10)==length(h) | rowSums(cross<=1e-10)==length(h)
}
agri_np_surface_candidates <- function(object,predictors,fixed=list(),support=c("observed","hull"),n=40L,
                                       objective=c("max","min"),price_ratios=NULL,B=0L,level=.95,seed=1,min_valid=.8) {
  support <- match.arg(support); objective <- match.arg(objective)
  if(!inherits(object,"agri_np_reg_fit")||length(object$integer_support)) .agri_stop("Requires a continuous fitted agriRank regression.")
  if(!is.character(predictors)||length(predictors)!=2L||anyNA(predictors)||anyDuplicated(predictors)||!all(predictors%in%object$numeric_predictors)) .agri_stop("Specify two distinct numeric modeled predictors.")
  if(!is.numeric(n)||length(n)!=1L||!is.finite(n)||n!=floor(n)||n<2L||n>100L) .agri_stop("n must be an integer from 2 to 100.")
  if(!is.numeric(B)||length(B)!=1L||!is.finite(B)||B!=floor(B)||B<0L||B==1L) .agri_stop("B must be zero or an integer >=2.")
  if(!is.numeric(level)||length(level)!=1L||!is.finite(level)||level<=0||level>=1) .agri_stop("Invalid level.")
  s <- .agri_fixed_grid(object,predictors,fixed); obs <- unique(s$data[predictors]); rownames(obs) <- NULL
  if(nrow(obs)<3L) .agri_stop("At least three distinct observed dose combinations are required.")
  # Check non-collinearity also for the discrete observed-combination option.
  invisible(.agri_surface_hull(obs,obs))
  grid <- obs
  if(support=="hull") {
    ax <- lapply(obs,function(x) seq(min(x),max(x),length.out=n))
    g <- expand.grid(ax,KEEP.OUT.ATTRS=FALSE,stringsAsFactors=FALSE)
    grid <- unique(rbind(obs,g[.agri_surface_hull(obs,g),,drop=FALSE])); rownames(grid) <- NULL
  }
  cost <- rep(0,nrow(grid))
  if(!is.null(price_ratios)) {
    if(objective!="max"||!is.numeric(price_ratios)||length(price_ratios)!=2L||any(!is.finite(price_ratios)|price_ratios<0)||
       anyDuplicated(names(price_ratios))||!setequal(names(price_ratios),predictors)) .agri_stop("Economic maximization requires two named nonnegative input/output price ratios.")
    cost <- drop(as.matrix(grid[predictors]) %*% price_ratios[predictors])
    if(any(!is.finite(cost))) .agri_stop("Nonfinite input cost.")
  }
  grid <- .agri_fill_fixed(grid,object,fixed); fit <- .agri_curve_pred(object,grid); u <- fit-cost
  if(any(!is.finite(u))) .agri_stop("Nonfinite net response.")
  best <- if(objective=="max") max(u) else min(u); tol <- sqrt(.Machine$double.eps)*max(1,abs(best))
  tab <- cbind(grid,fit=fit,input_cost=cost,utility=u,point_optimal=abs(u-best)<=tol)
  ans <- list(table=tab,objective=objective,support=support,fixed=fixed,price_ratios=price_ratios,bootstrap=NULL,
    interpretation="Finite-grid conditional optimum. Hull membership prevents geometric extrapolation in two axes only, not sparse interior or joint extrapolation with fixed numeric covariates. No global continuous optimum is implied.")
  if(B>0L) {
    if(length(object$block)||!identical(object$spatial %||% "none","none")) .agri_stop("Surface bootstrap currently requires independent observations; use B=0 for conditional point predictions.")
    if(nrow(grid)*B>5e6) .agri_stop("Reduce grid or B to fit joint bootstrap memory budget.")
    bt <- agri_np_bootstrap(object,newdata=grid,B=B,level=level,seed=seed,min_valid=min_valid,band="simultaneous")
    ans$table$lower <- bt$lower-cost; ans$table$upper <- bt$upper-cost
    ans$table$candidate <- if(objective=="max") ans$table$upper>=max(ans$table$lower) else ans$table$lower<=min(ans$table$upper)
    ans$bootstrap <- list(summary=attr(bt,"bootstrap_summary"),diagnostics=attr(bt,"diagnostics"),level=level,
       interpretation="Exploratory candidate set from simultaneous band inversion; conditional on fixed prices and model.")
  }
  ans
}
