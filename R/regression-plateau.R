# Constrained weighted profile least squares on a finite dose domain.
.agri_plateau_profile <- function(x,y,w,model) {
  u <- sort(unique(x)); origin <- min(u); scale <- diff(range(u))
  xx <- (x-origin)/scale; uu <- (u-origin)/scale
  power <- if(model=="linear_plateau") 1 else 2
  at <- function(k) {
    z <- -pmax(k-xx,0)^power
    zbar <- stats::weighted.mean(z,w); ybar <- stats::weighted.mean(y,w)
    den <- sum(w*(z-zbar)^2)
    if(den<=0) return(list(loss=Inf))
    slope <- max(0,sum(w*(z-zbar)*(y-ybar))/den)
    plateau <- ybar-slope*zbar
    list(loss=sum(w*(y-plateau-slope*z)^2),k=k,plateau=plateau,slope=slope)
  }
  # Include endpoints and every observed dose; search local minima between knots.
  grid <- sort(unique(c(seq(uu[2L],uu[length(uu)-1L],length.out=201L),uu[2L:(length(uu)-1L)])))
  losses <- vapply(grid,function(k) at(k)$loss,numeric(1))
  j <- which.min(losses); best <- at(grid[j]);
  for(i in seq_len(length(grid)-2L)+1L) {
    if(losses[i]<=losses[i-1L] && losses[i]<=losses[i+1L] && (losses[i]<losses[i-1L] || losses[i]<losses[i+1L])) {
      z <- stats::optimize(function(k) at(k)$loss,c(grid[i-1L],grid[i+1L]),tol=1e-9)
      if(z$objective<best$loss) best <- at(z$minimum)
    }
  }
  if(!is.finite(best$loss)||best$slope<=sqrt(.Machine$double.eps)*max(1,abs(best$plateau))) .agri_stop("Positive dose response not identified; breakpoint is not estimable.")
  list(breakpoint=origin+scale*best$k,plateau=best$plateau,coefficient=best$slope/scale^power,
    loss=best$loss, boundary=abs(best$k-uu[2L])<1e-6 || abs(best$k-uu[length(uu)-1L])<1e-6,
    support=range(x),power=power)
}
.agri_plateau_eval <- function(f,x) f$plateau-f$coefficient*pmax(f$breakpoint-x,0)^f$power
agri_np_plateau <- function(formula,data,model=c("linear_plateau","quadratic_plateau"),weights=NULL,
                            B=0L,level=.95,seed=1,min_valid=.8,n=100L) {
  model <- match.arg(model)
  if(!inherits(formula,"formula")||length(formula)!=3L||!is.symbol(formula[[2L]])||!is.symbol(formula[[3L]])) .agri_stop("Use a simple response ~ dose formula; independent plots only.")
  data <- as.data.frame(data); v <- all.vars(formula); .check_vars(v,data)
  if(length(v)!=2L) .agri_stop("Response and dose must differ.")
  y <- data[[v[1L]]]; x <- data[[v[2L]]]; w <- weights %||% rep(1,length(x))
  if(!is.numeric(x)||!is.numeric(y)||!is.null(dim(x))||!is.null(dim(y))||any(!is.finite(x))||any(!is.finite(y))||length(unique(x))<4L) .agri_stop("Plateau needs finite numeric response and at least four distinct doses.")
  if(!is.numeric(w)||!is.null(dim(w))||length(w)!=length(x)||any(!is.finite(w)|w<=0)) .agri_stop("Supply one positive finite weight per row.")
  if(!is.numeric(n)||length(n)!=1L||!is.finite(n)||n!=floor(n)||n<2L) .agri_stop("Invalid grid size.")
  if(!is.numeric(B)||length(B)!=1L||!is.finite(B)||B!=floor(B)||B<0L||B==1L) .agri_stop("B must be zero or an integer >=2.")
  if(!is.numeric(level)||length(level)!=1L||!is.finite(level)||level<=0||level>=1) .agri_stop("Invalid level.")
  f <- .agri_plateau_profile(x,y,w,model); grid <- sort(unique(c(seq(min(x),max(x),length.out=n),f$breakpoint)))
  point <- c(breakpoint=f$breakpoint,plateau=f$plateau,coefficient=f$coefficient)
  tab <- data.frame(term=names(point),estimate=unname(point)); curve <- data.frame(dose=grid,fit=.agri_plateau_eval(f,grid))
  out <- list(model=model,parameters=tab,curve=curve,observed=data.frame(dose=x,response=y,weight=w),
    fitted=.agri_plateau_eval(f,x),profile=f,bootstrap=NULL,interpretation="Exploratory; independent plots and fixed observed dose design.")
  if(f$boundary) .agri_warn("Breakpoint is at a search boundary; do not interpret as an interior optimum.")
  if(B>0L) {
    .agri_boot_validate(B,level,min_valid); plan <- .agri_boot_plan(data.frame(dose=x),"stratified",strata="dose")
    res <- .agri_boot_run(B,seed,FALSE,function(b) .agri_boot_attempt(function() {
      ii <- .agri_boot_draw(plan)$indices; z <- .agri_plateau_profile(x[ii],y[ii],w[ii],model)
      c(z$breakpoint,z$plateau,z$coefficient,.agri_plateau_eval(z,grid))
    },stage="profile"))
    a <- .agri_boot_collect(res,3L+length(grid),min_valid)
    allpoint <- c(unname(point),curve$fit); ci <- .agri_boot_ci(allpoint,a$draws[,a$valid,drop=FALSE],level,"percentile")
    out$parameters$lower <- ci$lower[1:3]; out$parameters$upper <- ci$upper[1:3]
    out$curve$lower <- ci$lower[-(1:3)]; out$curve$upper <- ci$upper[-(1:3)]
    out$bootstrap <- list(summary=a$summary,diagnostics=a$ledger,level=level,method="dose-stratified percentile; exploratory")
  }
  class(out) <- "agri_np_plateau"; out
}
predict.agri_np_plateau <- function(object,newdata=NULL,...) {
  if(is.null(newdata)) return(object$fitted)
  if(!is.numeric(newdata)||any(!is.finite(newdata))||any(newdata<min(object$profile$support)|newdata>max(object$profile$support))) .agri_stop("Supply finite numeric doses within observed support.")
  .agri_plateau_eval(object$profile,newdata)
}
