#' Editorial tables of stored regression results
#' @export
agri_regression_table <- function(x,what=c("metrics","predictions","coefficients","curve","optimum","diagnostics"),
                                  result=NULL,digits=3L,decimal_mark=".",response_unit=NULL,predictor_unit=NULL) {
  what <- match.arg(what)
  notes <- "Stored results only; no model selection, bootstrap or confidence interval is recalculated."
  context <- list(what=what,response_unit=response_unit,predictor_unit=predictor_unit)
  if(inherits(x,"agri_np_reg_fit")) {
    context <- c(context,list(method=x$method,response=x$response,predictor=x$primary_predictor,spatial=x$spatial,block=x$block))
    tab <- if(!is.null(result)) result else switch(what,
      metrics=x$metrics,
      predictions=agri_table(x,what="predictions",format="data.frame"),
      .agri_stop("Supply a previously computed result for this table; no implicit model fitting or resampling."))
  } else if(inherits(x,c("agri_np_dose_growth","agri_np_plateau"))) {
    context <- c(context,list(method=x$model,interpretation=x$interpretation,bootstrap=x$bootstrap$summary,ci_level=x$bootstrap$level,ci_method=x$bootstrap$method))
    tab <- if(!is.null(result)) result else switch(what,coefficients=x$parameters,curve=x$curve,
      predictions={if(nrow(x$observed)!=length(x$fitted)) .agri_stop("Stored predictions are misaligned."); cbind(x$observed,fitted=x$fitted,residual=x$observed$response-x$fitted)},
      diagnostics=data.frame(boundary=x$profile$boundary),
      .agri_stop("Supply a previously computed result for this table."))
  } else .agri_stop("Unsupported regression object.")
  if(!is.data.frame(tab)||!nrow(tab)) .agri_stop("A nonempty stored result data frame is required.")
  # Response and predictor units are explicit metadata; parameter units can vary.
  context$result_interval <- list(method=attr(tab,"ci_method"),level=attr(tab,"level"),band=attr(tab,"band"),summary=attr(tab,"bootstrap_summary"))
  agri_publication_table(tab,caption=paste("Regression:",what),digits=digits,decimal_mark=decimal_mark,
    notes=c(notes,"Parameter units depend on the model; response/predictor units are not assigned indiscriminately to coefficients."),metadata=context)
}
