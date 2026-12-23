.agri_cv_k <- function(kfold,n) {
  if(!is.numeric(kfold)||length(kfold)!=1L||!is.finite(kfold)||kfold!=floor(kfold)||kfold<2L||n<2L) .agri_stop("Cross-validation needs integer kfold >= 2 and at least two rows.")
  as.integer(min(kfold,n))
}
# Explicit finite-grid decisions for the new nonlinear models, including price
# scenarios and tied optima; no derivative root or extrapolation is required.
agri_dose_decision <- function(object,doses=NULL,price_ratios=c(agronomic=0),n=201L) {
  if(!inherits(object,c("agri_np_plateau","agri_np_dose_growth"))) .agri_stop("Supply an agri_np_plateau or agri_np_dose_growth fit.")
  support <- if(inherits(object,"agri_np_plateau")) object$profile$support else object$support
  if(is.null(doses)) {
    if(!is.numeric(n)||length(n)!=1L||!is.finite(n)||n!=floor(n)||n<2L) .agri_stop("Invalid grid size.")
    doses <- sort(unique(c(seq(support[1L],support[2L],length.out=n),object$profile$breakpoint)))
  }
  if(!is.numeric(doses)||!is.null(dim(doses))||!length(doses)||any(!is.finite(doses))||any(doses<support[1L]|doses>support[2L])) .agri_stop("Candidate doses must be finite and inside observed support.")
  if(!is.numeric(price_ratios)||!length(price_ratios)||any(!is.finite(price_ratios)|price_ratios<0)) .agri_stop("Use finite nonnegative input/output price ratios.")
  labs <- names(price_ratios) %||% paste0("scenario_",seq_along(price_ratios))
  if(anyNA(labs)||any(!nzchar(labs))||anyDuplicated(labs)) .agri_stop("Price scenario names must be unique and nonempty.")
  doses <- sort(unique(doses)); fit <- as.numeric(stats::predict(object,doses))
  if(any(!is.finite(fit))) .agri_stop("Nonfinite predicted response.")
  tab <- do.call(rbind,lapply(seq_along(price_ratios),function(j) {
    u <- fit-price_ratios[j]*doses; if(any(!is.finite(u))) .agri_stop("Nonfinite utility.")
    tol <- sqrt(.Machine$double.eps)*max(1,abs(max(u)))
    data.frame(scenario=labs[j],price_ratio=unname(price_ratios[j]),dose=doses,fit=fit,utility=u,
      optimal=abs(u-max(u))<=tol,stringsAsFactors=FALSE)
  }))
  list(table=tab,optima=tab[tab$optimal,,drop=FALSE],support=support,
       interpretation="Conditional point decisions on supplied finite grid; all ties retained. Fixed prices; no confidence set or global continuous optimum.")
}
