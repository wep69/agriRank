# Explicit parametric covariance adapter; not a rank-based regression or GAMM.
agri_reg_correlated <- function(formula,data,correlation=c("continuous_ar1","spatial_exponential"),
                                group=NULL,coordinates,method=c("REML","ML")) {
  correlation <- match.arg(correlation); method <- match.arg(method)
  .require_pkg("nlme","Gaussian correlated regression")
  if(!inherits(formula,"formula")||length(formula)!=3L||!is.symbol(formula[[2L]])) .agri_stop("Use a named numeric response and an explicit mean formula.")
  data <- as.data.frame(data); .check_vars(all.vars(formula),data)
  if(!is.null(attr(stats::terms(formula),"offset"))) .agri_stop("Offsets are not supported by this GLS adapter.")
  need <- if(correlation=="continuous_ar1") 1L else 2L
  if(!is.character(coordinates)||length(coordinates)!=need||anyNA(coordinates)||anyDuplicated(coordinates)) .agri_stop("Supply one time coordinate or two spatial coordinates as required.")
  if(correlation=="continuous_ar1"&&is.null(group)) .agri_stop("Continuous AR1 needs a subject/group identifier.")
  if(!is.null(group)&&(!is.character(group)||length(group)!=1L||is.na(group)||group%in%coordinates)) .agri_stop("Group must name one distinct identifier.")
  .check_vars(c(coordinates,group),data)
  if(any(make.names(c(coordinates,group))!=c(coordinates,group))) .agri_stop("Coordinate and group names must be syntactically valid R names.")
  if(any(!vapply(data[coordinates],function(v) is.numeric(v)&&is.null(dim(v))&&all(is.finite(v)),logical(1)))) .agri_stop("Coordinates must be finite numeric vectors.")
  if(!is.null(group)) {
    g <- data[[group]]
    if(anyNA(g)||any(!nzchar(as.character(g)))||(is.numeric(g)&&any(!is.finite(g)))) .agri_stop("Group identifiers must be complete and finite.")
    data[[group]] <- factor(g)
  }
  if(anyDuplicated(data[c(group,coordinates)])) .agri_stop("Duplicate coordinates within group; aggregate technical replicates or specify the experimental structure explicitly.")
  if(!is.null(group)&&all(table(data[[group]])<2L)) .agri_stop("No group has repeated observations.")
  mf <- stats::model.frame(formula,data=data,na.action=stats::na.fail)
  y <- stats::model.response(mf)
  if(!is.numeric(y)||!is.null(dim(y))||any(!is.finite(y))||any(!vapply(mf,function(v) !is.numeric(v)||all(is.finite(v)),logical(1)))) .agri_stop("GLS mean model requires complete finite response and covariates.")
  if(nrow(mf)!=nrow(data)) .agri_stop("Mean model rows are not aligned with coordinates.")
  rhs <- paste(coordinates,collapse="+"); if(!is.null(group)) rhs <- paste(rhs,"|",group)
  cf <- stats::as.formula(paste("~",rhs))
  cor <- if(correlation=="continuous_ar1") nlme::corCAR1(value=.2,form=cf) else nlme::corExp(form=cf,nugget=TRUE)
  fit <- nlme::gls(model=formula,data=data,correlation=cor,method=method,na.action=stats::na.fail)
  attr(fit,"agri_dependence") <- list(correlation=correlation,coordinates=coordinates,group=group,
    scope="Gaussian GLS fixed mean model; independent groups, common covariance parameters; no random environment effects or bootstrap integration.")
  fit
}
