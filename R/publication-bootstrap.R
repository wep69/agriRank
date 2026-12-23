#' Editorial bootstrap intervals and replication diagnostics
#' @export
agri_bootstrap_table <- function(x,what=c("intervals","summary","replications"),digits=3L,decimal_mark=".") {
  what <- match.arg(what)
  if(is.data.frame(x)) {
    tab <- x; summary <- attr(x,"bootstrap_summary"); ledger <- attr(x,"diagnostics")
    context <- list(method=attr(x,"ci_method"),level=attr(x,"level"),band=attr(x,"band"),scope=attr(x,"inference_scope"),seed=attr(x,"seed"))
    if(is.null(summary)&&all(c("B_requested","B_valid")%in%names(x))) summary <- unique(x[c("B_requested","B_valid")])
  } else if(is.list(x)) {
    tab <- x$table %||% x$parameters; summary <- x$bootstrap_summary %||% x$bootstrap$summary
    ledger <- x$diagnostics %||% x$bootstrap$diagnostics
    context <- list(method=x$bootstrap$method,level=x$level %||% x$bootstrap$level,scope=x$sampling_scope,inference_status=x$inference_status)
  } else .agri_stop("Supply a stored bootstrap result.")
  # Avoid claiming convergence from finite predictions; use the actual ledger.
  if(what=="replications") {
    if(!is.data.frame(ledger)||!nrow(ledger)) .agri_stop("No stored replication ledger.")
    tab <- ledger
  } else if(what=="summary") {
    if(is.null(summary)) .agri_stop("No stored bootstrap summary.")
    if(is.data.frame(summary)) tab <- summary else {
      fields <- intersect(c("B_requested","B_valid","valid_fraction","warnings"),names(summary))
      if(!length(fields)||any(lengths(summary[fields])!=1L)) .agri_stop("Unsupported bootstrap summary structure.")
      tab <- as.data.frame(summary[fields],stringsAsFactors=FALSE)
    }
    if(all(c("B_requested","B_valid")%in%names(tab))) {
      b <- tab$B_requested; v <- tab$B_valid
      if(!is.numeric(b)||!is.numeric(v)||any(!is.finite(b)|!is.finite(v)|b<=0|v<0|v>b|b!=floor(b)|v!=floor(v))) .agri_stop("Invalid replication counts.")
      if("valid_fraction"%in%names(tab)&&any(!is.finite(tab$valid_fraction)|abs(tab$valid_fraction-v/b)>1e-10)) .agri_stop("Inconsistent valid replication fraction.")
      tab$B_failed <- b-v; tab$valid_fraction <- v/b
    }
  }
  if(!is.data.frame(tab)||!nrow(tab)) .agri_stop("No stored bootstrap table for this component.")
  if(what=="intervals" && is.null(summary)&&is.null(ledger)&&!any(c("B_requested","B_valid")%in%names(tab))) .agri_stop("No bootstrap provenance in this result.")
  context$bootstrap_summary <- summary
  agri_publication_table(tab,caption=paste("Bootstrap:",what),digits=digits,decimal_mark=decimal_mark,
    notes=c("Replicate counts describe computational success, not inferential validity.","Intervals may be exploratory; preserve the stated resampling unit, estimand, level and multiplicity. No new intervals or p-values are computed."),metadata=context)
}
