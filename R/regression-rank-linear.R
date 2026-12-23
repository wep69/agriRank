agri_rank_linear <- function(formula, data) {
  if (!inherits(formula,"formula") || length(formula)!=3L || !is.symbol(formula[[2L]])) .agri_stop("Supply a linear formula with a named response.")
  mf <- stats::model.frame(formula, data, na.action=stats::na.fail)
  y <- stats::model.response(mf); X <- stats::model.matrix(formula,mf)
  if (!is.numeric(y) || !is.null(dim(y)) || any(!is.finite(y)) || any(!is.finite(X)) || nrow(X)<=ncol(X) || qr(X)$rank<ncol(X)) .agri_stop("Rank regression needs a finite full-rank model with residual degrees of freedom.")
  if (attr(stats::terms(formula),"intercept")!=1L) .agri_stop("Rank adapter requires an intercept.")
  .require_pkg("Rfit","rank-based linear regression")
  Rfit::rfit(formula,data=data)
}
