# Common resampling of empirical relative effects; not the omnibus estimand automatically.
.effect_boot_joint <- function(x,C,estimand,B,seed,parallel,min_valid,level) {
  if(!inherits(x,"agri_rank_fit")) .agri_stop("`x` must be an agri_rank_fit.")
  .agri_boot_validate(B,level,min_valid); .effect_boot_validate(B,level)
  if(!identical(x$estimand,"relative_effect")) .agri_stop("A relative_effect fit is required.")
  if(!is.null(x$engine$effects) || inherits(x$engine,"agri_incomplete_wild"))
    .agri_stop("Use the engine-specific relative-effect inference for this fit.")
  cell <- .interaction_key(x$design$data,x$design$predictors)
  cells <- levels(cell); plan <- .effect_boot_plan(x,cell)
  if(!is.null(C)) C <- .validate_effect_C(C,cells)
  stat <- function(g) {
    e <- .rank_mixture_effects(g)[[estimand]]
    if(is.null(C)) e else as.numeric(C %*% e)
  }
  point <- stat(plan$groups)
  if(any(!is.finite(point))) .agri_stop("Requested effect is not estimable.")
  names(point) <- if(is.null(C)) cells else rownames(C)
  res <- .agri_boot_run(B,seed,parallel,function(i) .agri_boot_attempt(function() stat(plan$draw())))
  z <- .agri_boot_collect(res,length(point),min_valid)
  list(point=point,draws=z$draws,valid=z$valid,ledger=z$ledger,summary=z$summary,
       C=C,method=plan$method,estimand=estimand,
       scope=if(length(x$design$block)) "population of independent complete blocks" else "independent complete responses within treatment cells")
}
.effect_boot_table <- function(z,level,method,family=rep("all",length(z$point))) {
  good <- z$draws[,z$valid,drop=FALSE]; point <- z$point
  if(length(family)!=length(point) || anyNA(family)) .agri_stop("Invalid contrast family identifiers.")
  ci <- .agri_boot_ci(point,good,level,if(method=="simultaneous") "percentile" else method)
  lower <- ci$lower; upper <- ci$upper; p <- pa <- critical <- rep(NA_real_,length(point))
  if(method=="simultaneous") for(i in split(seq_along(point),family)) {
    a <- .agri_fixed_max_band(point[i],good[i,,drop=FALSE],level,
           null=if(is.null(z$C)) NULL else rep(0,length(i)))
    lower[i] <- a$lower; upper[i] <- a$upper; critical[i] <- a$critical
    if(!is.null(z$C)) {p[i] <- a$p_value; pa[i] <- a$p_adjusted}
  }
  out <- data.frame(target=names(point),estimate=as.numeric(point),SE=ci$se,bias=ci$bias,
        lower=lower,upper=upper,p_value=p,p_adjusted=pa,critical=critical,
        estimand=z$estimand,ci_method=method,ci_level=level,adjustment_family=as.character(family),
        B_requested=ncol(z$draws),B_valid=sum(z$valid),bootstrap_method=z$method,
        bootstrap_scope=z$scope,inference_status="exploratory; calibration pending",stringsAsFactors=FALSE)
  attr(out,"diagnostics") <- z$ledger; attr(out,"bootstrap_summary") <- z$summary
  attr(out,"contrast_matrix") <- z$C
  out
}

#' Joint bootstrap for relative effects or their contrasts
#' @export
agri_effect_bootstrap <- function(x, C=NULL, estimand=c("weighted","unweighted"),
                                  B=1999L, level=.95, seed=1,
                                  method=c("percentile","basic","normal","simultaneous"),
                                  parallel=FALSE, min_valid=.8, keep_replicates=FALSE) {
  estimand <- match.arg(estimand); method <- match.arg(method)
  z <- .effect_boot_joint(x,C,estimand,B,seed,parallel,min_valid,level)
  out <- .effect_boot_table(z,level,method)
  if(isTRUE(keep_replicates)) attr(out,"replicates") <- z$draws
  out
}
