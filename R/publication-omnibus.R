#' Editorial omnibus table without recomputing tests
#' @export
agri_omnibus_table <- function(x,digits=3L,decimal_mark=".",p_digits=3L) {
  if(!inherits(x,c("agri_rank_fit","agri_multivariate_fit","agri_ancova_fit"))) .agri_stop("A supported experimental fit is required.")
  tab <- x$omnibus
  if(is.null(tab)||!is.data.frame(tab)||!nrow(tab)) .agri_stop("No stored omnibus results.")
  # Native columns (including alternate p-values and denominator df) stay intact.
  if(!"effect"%in%names(tab)) {
    labs <- .agri_effect_labels(tab)
    if(length(labs)!=nrow(tab)) .agri_stop("Omnibus effects cannot be aligned.")
    tab <- cbind(effect=labs,tab)
  }
  method <- x$engine$method %||% x$method %||% "not recorded"
  pcols <- names(tab)[tolower(names(tab))%in%c("p_value","p_adjusted","p.value","p-value","pvalue","pr(>f)","p(>f)","p_boot","p_asymptotic","resampled p(>f)","parametric p(>f)")]
  pcols <- pcols[vapply(tab[pcols],is.numeric,logical(1))]
  agri_publication_table(tab,caption="Omnibus experimental tests",digits=digits,decimal_mark=decimal_mark,p_digits=p_digits,p_columns=pcols,
    notes=c("Native test statistics, degrees of freedom and p-values are retained; not all engines use an F statistic.","Omnibus tests do not identify individual treatment differences."),
    metadata=list(method=method,design=x$design$design,response=x$response,estimand=x$estimand,missing=x$missing,seed=x$seed))
}
