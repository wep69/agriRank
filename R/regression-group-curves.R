# Explicit conditional prediction contract: no hidden reference levels.
.agri_fixed_grid <- function(object, varying, fixed) {
  vars <- unique(c(object$predictors,object$block,object$coords))
  need <- setdiff(vars,varying)
  if(!is.list(fixed)||!setequal(names(fixed) %||% character(),need)||anyDuplicated(names(fixed))) .agri_stop("Supply exactly one fixed value for every non-varying predictor, block and coordinate: ",paste(need,collapse=", "))
  keep <- rep(TRUE,nrow(object$data))
  for(v in need) {
    x <- object$data[[v]]; val <- fixed[[v]]
    if(length(val)!=1L||is.na(val)) .agri_stop("Invalid fixed value for ",v)
    if(is.numeric(x)) {
      if(!is.numeric(val)||!is.finite(val)||val<min(x)||val>max(x)) .agri_stop("Fixed numeric value outside observed range: ",v)
    } else {
      if(!as.character(val)%in%as.character(x)) .agri_stop("Unobserved fixed level: ",v)
      keep <- keep & as.character(x)==as.character(val)
    }
  }
  if(!any(keep)) .agri_stop("Fixed qualitative combination is unobserved.")
  list(data=object$data[keep,,drop=FALSE],vars=vars,fixed=fixed)
}
.agri_fill_fixed <- function(grid,object,fixed) {
  for(v in names(fixed)) {
    x <- object$data[[v]]; val <- fixed[[v]]
    grid[[v]] <- if(is.factor(x)) factor(rep(as.character(val),nrow(grid)),levels=levels(x),ordered=is.ordered(x)) else rep(val,nrow(grid))
  }
  grid
}
.agri_curve_pred <- function(object,grid) {
  p <- agri_np_predict(object,grid,extrapolation="error",extrapolation_tol=0)
  if(!is.numeric(p)||length(p)!=nrow(grid)||any(!is.finite(p))) .agri_stop("Nonfinite or misaligned scalar predictions.")
  as.numeric(p)
}
agri_np_group_curves <- function(object,predictor,group,fixed=list(),n=50L,B=0L,level=.95,seed=1,min_valid=.8) {
  if(!inherits(object,"agri_np_reg_fit")||length(object$integer_support)) .agri_stop("Requires a continuous fitted agriRank regression.")
  if(!is.character(predictor)||length(predictor)!=1L||!predictor%in%object$numeric_predictors||
     !is.character(group)||length(group)!=1L||!group%in%object$predictors||!is.factor(object$data[[group]])||identical(group,predictor)) .agri_stop("Choose a numeric predictor and modeled factor.")
  if(!is.numeric(n)||length(n)!=1L||!is.finite(n)||n!=floor(n)||n<2L||n>500L) .agri_stop("n must be an integer from 2 to 500.")
  if(!is.numeric(B)||length(B)!=1L||!is.finite(B)||B!=floor(B)||B<0L||B==1L) .agri_stop("B must be zero or an integer >=2.")
  if(!is.numeric(level)||length(level)!=1L||!is.finite(level)||level<=0||level>=1) .agri_stop("Invalid level.")
  s <- .agri_fixed_grid(object,c(predictor,group),fixed); d <- s$data
  lev <- levels(d[[group]]); ranges <- lapply(lev,function(g) d[[predictor]][as.character(d[[group]])==g])
  if(length(lev)<2L||any(lengths(lapply(ranges,unique))<2L)) .agri_stop("Each factor level needs at least two distinct observed predictor values in the fixed qualitative stratum.")
  lo <- max(vapply(ranges,min,numeric(1))); hi <- min(vapply(ranges,max,numeric(1)))
  if(lo>=hi) .agri_stop("No nontrivial common observed predictor range.")
  dose <- seq(lo,hi,length.out=n)
  grid <- data.frame(x=rep(dose,length(lev)),g=factor(rep(lev,each=n),levels=lev,ordered=is.ordered(d[[group]])))
  names(grid) <- c(predictor,group); grid <- .agri_fill_fixed(grid,object,fixed)
  point <- .agri_curve_pred(object,grid); pairs <- utils::combn(seq_along(lev),2L)
  left <- unlist(lapply(pairs[1L,],function(i) (i-1L)*n+seq_len(n)),use.names=FALSE)
  right <- unlist(lapply(pairs[2L,],function(i) (i-1L)*n+seq_len(n)),use.names=FALSE)
  tab <- data.frame(predictor=rep(dose,ncol(pairs)),group1=rep(lev[pairs[1L,]],each=n),group2=rep(lev[pairs[2L,]],each=n),estimate=point[left]-point[right])
  ans <- list(curves=cbind(grid,fit=point),contrasts=tab,range=c(lo,hi),fixed=fixed,
    interpretation="Conditional response-scale differences, not a global interaction test. Common marginal support within the fixed qualitative stratum; additional numeric covariates may still extrapolate jointly.",bootstrap=NULL)
  if(B>0L) {
    if(length(object$block)||!identical(object$spatial %||% "none","none")) .agri_stop("Joint curve bootstrap currently requires independent observations; blocked or spatial fits may use B=0 for conditional predictions.")
    if(nrow(grid)*B>5e6||nrow(tab)*B>5e6) .agri_stop("Reduce grid size or B to fit the joint bootstrap memory budget.")
    bt <- agri_np_bootstrap(object,newdata=grid,B=B,level=level,seed=seed,min_valid=min_valid,keep_replicates=TRUE)
    draws <- attr(bt,"replicates"); ok <- colSums(!is.finite(draws))==0L; draws <- draws[,ok,drop=FALSE]
    band <- .agri_fixed_max_band(point,draws,level)
    con <- .agri_fixed_max_band(tab$estimate,draws[left,,drop=FALSE]-draws[right,,drop=FALSE],level)
    ans$curves$lower <- band$lower; ans$curves$upper <- band$upper
    ans$contrasts$lower <- con$lower; ans$contrasts$upper <- con$upper; ans$contrasts$se <- con$se
    ans$bootstrap <- list(summary=attr(bt,"bootstrap_summary"),diagnostics=attr(bt,"diagnostics"),level=level,
      families="Separate simultaneous bands: all curve points; all pairwise differences. Exploratory; not jointly adjusted across both families.")
  }
  ans
}
