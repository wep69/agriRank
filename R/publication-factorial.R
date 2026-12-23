#' Editorial comparisons and directional grouping letters
#' @export
agri_comparison_table <- function(x,layout=c("long","wide"),digits=2L,decimal_mark=".",p_digits=3L,response_unit=NULL) {
  layout <- match.arg(layout)
  if(inherits(x,c("agri_factorial_cld","agri_curve_cld"))) {
    raw <- x$table; view <- agri_cld_table(x,digits=digits,layout=layout,decimal_mark=decimal_mark)
    z <- agri_publication_table(raw,caption=x$caption,digits=digits,decimal_mark=decimal_mark,p_digits=p_digits,
      notes=c("Letters are conditional on direction and stratum; shared letters do not establish equivalence.","Descriptive response summaries and test estimands may be on different scales."),
      metadata=list(factors=x$factors,scope=x$scope,adjustment=x$adjustment,alpha=x$alpha,comparisons=x$comparisons,layout=layout,response_unit=response_unit))
    # Keep the raw long table even when the presentation pivots into columns.
    z$display <- view
    z$metadata$column_labels <- stats::setNames(names(view),names(view))
    return(z)
  }
  if(layout!="long") .agri_stop("Wide layout requires a directional CLD result.")
  if(!is.data.frame(x)||!nrow(x)||!any(c("p_adjusted","p_value","estimate","A")%in%names(x))) .agri_stop("Supply a stored comparison or contrast table.")
  agri_publication_table(x,caption="Treatment comparisons and contrasts",digits=digits,decimal_mark=decimal_mark,p_digits=p_digits,
    notes=c("Adjusted and unadjusted p-values are distinct. No additional multiplicity adjustment or grouping is computed.","Missing test results are not evidence of no difference."),
    metadata=list(response_unit=response_unit,adjustment=attr(x,"adjustment"),interval_scope=attr(x,"inference_scope")))
}
