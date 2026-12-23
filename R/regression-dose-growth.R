# Shape profiles on standardized predictors; weighted least squares conditional
# on the nonlinear parameters. Increasing response only; not a rank estimator.
.agri_growth_shape <- function(z,p,model) {
  r <- exp(p[1L]); m <- if(length(p)>1L) p[2L] else 0
  switch(model, mitscherlich=-expm1(-r*z), emax=z/(r+z),
    log_logistic=stats::plogis(r*(log(z)-m)), logistic=stats::plogis(r*(z-m)),
    gompertz=exp(-exp(pmin(700,-r*(z-m)))),
    richards=exp(stats::plogis(r*(z-m),log.p=TRUE)/exp(p[3L])))
}
.agri_growth_profile <- function(x,y,w,model,origin,scale) {
  z <- (x-origin)/scale
  lo <- log(.01); hi <- log(100)
  lower <- if(model %in% c("mitscherlich","emax")) lo else c(lo,if(model=="log_logistic") -8 else -2)
  upper <- if(model %in% c("mitscherlich","emax")) hi else c(hi,if(model=="log_logistic") 4 else 3)
  if(model=="richards") {lower <- c(lower,log(.05)); upper <- c(upper,log(20))}
  w <- w/max(w)
  eval <- function(p) {
    h <- .agri_growth_shape(z,p,model); hm <- stats::weighted.mean(h,w); ym <- stats::weighted.mean(y,w)
    den <- sum(w*(h-hm)^2)
    if(!is.finite(den)||den<1e-14) return(list(loss=1e100,amplitude=0,baseline=ym))
    a <- max(0,sum(w*(h-hm)*(y-ym))/den); b <- ym-a*hm
    list(loss=sum(w*(y-b-a*h)^2),baseline=b,amplitude=a)
  }
  starts <- if(length(lower)==1L) matrix(log(c(.1,1,10)),ncol=1L) else
    as.matrix(expand.grid(log(c(.3,2,10)),if(model=="log_logistic") c(-2,-.5,0) else c(.1,.5,.9)))
  if(model=="richards") starts <- rbind(cbind(starts,0),cbind(starts,log(.3)),cbind(starts,log(3)))
  fits <- lapply(seq_len(nrow(starts)),function(i) tryCatch(stats::optim(starts[i,],function(p) eval(p)$loss,
     method="L-BFGS-B",lower=lower,upper=upper,control=list(maxit=500)),error=function(e) NULL))
  ok <- vapply(fits,function(f) !is.null(f)&&f$convergence==0L&&is.finite(f$value),logical(1))
  if(!any(ok)) .agri_stop("No converged dose-response profile.")
  fits <- fits[ok]; best <- fits[[which.min(vapply(fits,`[[`,numeric(1),"value"))]]; a <- eval(best$par)
  if(!is.finite(a$amplitude)||a$amplitude<=sqrt(.Machine$double.eps)*max(1,abs(a$baseline))) .agri_stop("Increasing response is not identified.")
  list(baseline=a$baseline,amplitude=a$amplitude,shape=unname(as.numeric(best$par)),model=model,origin=origin,scale=scale,
       loss=a$loss,converged_starts=sum(ok),starts=length(ok),
       boundary=any(abs(best$par-lower)<1e-4|abs(best$par-upper)<1e-4))
}
.agri_growth_eval <- function(f,x) f$baseline+f$amplitude*.agri_growth_shape((x-f$origin)/f$scale,f$shape,f$model)
.agri_growth_parameters <- function(f) {
  p <- c(baseline=f$baseline,upper_asymptote=f$baseline+f$amplitude)
  if(f$model=="emax") return(c(p,ED50=f$scale*exp(f$shape[1L])))
  if(f$model=="log_logistic") return(c(p,hill=exp(f$shape[1L]),ED50=f$scale*exp(f$shape[2L])))
  p <- c(p,rate=exp(f$shape[1L])/f$scale)
  if(length(f$shape)>1L) p <- c(p,location=f$origin+f$scale*f$shape[2L])
  if(length(f$shape)>2L) p <- c(p,shape=exp(f$shape[3L]))
  p
}
agri_np_dose_growth <- function(formula,data,model=c("mitscherlich","emax","log_logistic","logistic","gompertz","richards"),
                                weights=NULL,B=0L,level=.95,seed=1,min_valid=.8,n=100L) {
  model <- match.arg(model)
  if(!inherits(formula,"formula")||length(formula)!=3L||!is.symbol(formula[[2L]])||!is.symbol(formula[[3L]])) .agri_stop("Use response ~ dose or time; independent plots only.")
  data <- as.data.frame(data); v <- all.vars(formula); .check_vars(v,data)
  if(length(v)!=2L) .agri_stop("Response and predictor must differ.")
  x <- data[[v[2L]]]; y <- data[[v[1L]]]; w <- weights %||% rep(1,length(x))
  if(!is.numeric(x)||!is.numeric(y)||!is.null(dim(x))||!is.null(dim(y))||any(!is.finite(x))||any(!is.finite(y))||length(unique(x))<6L) .agri_stop("Need finite numeric response and at least six distinct predictor values.")
  if(!is.numeric(w)||!is.null(dim(w))||length(w)!=length(x)||any(!is.finite(w)|w<=0)) .agri_stop("Supply positive finite row weights.")
  if(!is.numeric(n)||length(n)!=1L||!is.finite(n)||n!=floor(n)||n<2L) .agri_stop("Invalid grid size.")
  if(!is.numeric(B)||length(B)!=1L||!is.finite(B)||B!=floor(B)||B<0L||B==1L) .agri_stop("B must be zero or an integer >=2.")
  if(!is.numeric(level)||length(level)!=1L||!is.finite(level)||level<=0||level>=1) .agri_stop("Invalid level.")
  dose <- model %in% c("mitscherlich","emax","log_logistic")
  if(dose&&any(x<0)) .agri_stop("Dose must be nonnegative.")
  origin <- if(dose) 0 else min(x); scale <- max(x)-origin
  if(!is.finite(scale)||scale<=0) .agri_stop("Invalid predictor range.")
  f <- .agri_growth_profile(x,y,w,model,origin,scale); grid <- seq(min(x),max(x),length.out=n)
  p <- .agri_growth_parameters(f); curve <- data.frame(predictor=grid,fit=.agri_growth_eval(f,grid))
  ans <- list(model=model,parameters=data.frame(term=names(p),estimate=unname(p)),curve=curve,
              observed=data.frame(predictor=x,response=y,weight=w),fitted=.agri_growth_eval(f,x),profile=f,support=range(x),bootstrap=NULL,
              interpretation="Increasing Gaussian mean curve; independent plots; asymptote and shape may be weakly identified.")
  if(f$boundary) .agri_warn("Shape parameter at numerical search boundary; inspect identification.")
  if(B>0L) {
    .agri_boot_validate(B,level,min_valid); plan <- .agri_boot_plan(data.frame(dose=x),"stratified",strata="dose")
    res <- .agri_boot_run(B,seed,FALSE,function(b) .agri_boot_attempt(function() {
      ii <- .agri_boot_draw(plan)$indices; g <- .agri_growth_profile(x[ii],y[ii],w[ii],model,origin,scale)
      if(g$boundary) .agri_warn("Shape parameter at search boundary.")
      c(.agri_growth_parameters(g),.agri_growth_eval(g,grid))
    },stage="profile"))
    a <- .agri_boot_collect(res,length(p)+length(grid),min_valid)
    ci <- .agri_boot_ci(c(p,curve$fit),a$draws[,a$valid,drop=FALSE],level,"percentile")
    j <- seq_along(p); ans$parameters$lower <- ci$lower[j]; ans$parameters$upper <- ci$upper[j]
    ans$curve$lower <- ci$lower[-j]; ans$curve$upper <- ci$upper[-j]
    ans$bootstrap <- list(summary=a$summary,diagnostics=a$ledger,level=level,method="dose-stratified percentile; exploratory")
  }
  class(ans) <- "agri_np_dose_growth"; ans
}
predict.agri_np_dose_growth <- function(object,newdata=NULL,...) {
  if(is.null(newdata)) return(object$fitted)
  if(!is.numeric(newdata)||!is.null(dim(newdata))||any(!is.finite(newdata))||any(newdata<min(object$support)|newdata>max(object$support))) .agri_stop("Supply finite numeric predictors within observed support.")
  .agri_growth_eval(object$profile,newdata)
}
