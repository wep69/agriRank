agri_np_nonlinear_quantile <- function(formula,data,start,tau=.5) {
  if (!inherits(formula,"formula") || length(formula)!=3L || !is.symbol(formula[[2L]])) .agri_stop("Supply a nonlinear formula with named response.")
  if (!is.numeric(tau)||length(tau)!=1L||!is.finite(tau)||tau<=0||tau>=1) .agri_stop("Invalid tau.")
  if (!length(start)||is.null(names(start))||any(!nzchar(names(start)))||anyDuplicated(names(start))||any(!vapply(as.list(start),function(z) is.numeric(z)&&length(z)==1L&&is.finite(z),logical(1)))) .agri_stop("Invalid starting parameters.")
  data <- as.data.frame(data); vars <- all.vars(formula)
  if(any(names(start)%in%names(data))||!all(names(start)%in%all.vars(formula[[3L]]))) .agri_stop("Starting parameters must be distinct from data columns and occur in the formula.")
  .check_vars(setdiff(vars,names(start)),data)
  d <- data[,setdiff(vars,names(start)),drop=FALSE]
  if(any(!stats::complete.cases(d))||any(vapply(d,function(z) is.numeric(z)&&any(!is.finite(z)),logical(1)))) .agri_stop("Incomplete or non-finite data.")
  if(!is.numeric(data[[as.character(formula[[2L]])]])||nrow(data)<=length(start)) .agri_stop("Numeric response and residual degrees of freedom required.")
  .require_pkg("quantreg","nonlinear quantile regression")
  z <- quantreg::nlrq(formula,data=data,start=as.list(start),tau=tau)
  if(any(!is.finite(stats::coef(z)))||any(!is.finite(stats::fitted(z)))) .agri_stop("Non-finite fit.")
  z
}
