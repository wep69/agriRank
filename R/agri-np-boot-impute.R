#' @export
agri_np_boot_impute <- function(formula, data, newdata, method="gam", m=5L,
                                 mice_method="pmm", B=999L, level=.95, seed=1,
                                 parallel=FALSE, min_valid=.8, keep_replicates=FALSE) {
  .require_pkg("mice","bootstrap then multiple imputation")
  .agri_boot_validate(B,level,min_valid)
  if(!inherits(formula,"formula") || !is.data.frame(data) || !is.data.frame(newdata) || !nrow(newdata) ||
     !is.numeric(m) || length(m)!=1L || !is.finite(m) || m<2 || m!=floor(m)) .agri_stop("Valid formula, data, prediction grid and at least two imputations required.")
  vars <- all.vars(formula); .check_vars(vars,data)
  d <- data[,vars,drop=FALSE]
  if(!anyNA(d)) .agri_stop("No missing modeled values; use ordinary regression bootstrap.")
  if(any(vapply(d,function(x) all(is.na(x)),logical(1)))) .agri_stop("Entirely missing modeled variable.")
  if(any(vapply(d,function(x) is.numeric(x) && any(is.infinite(x)),logical(1)))) .agri_stop("Infinite values are not missing-data codes.")
  estimate <- function(db) {
    imp <- if(anyNA(db)) mice::mice(db,m=m,method=mice_method,printFlag=FALSE) else NULL
    q <- vapply(seq_len(m),function(i) {
      di <- if(is.null(imp)) db else mice::complete(imp,i)
      if(anyNA(di)) .agri_stop("Imputation did not complete modeled values.")
      fi <- agri_np_regression(formula,di,method=method,na_action="fail")
      .agri_boot_check_refit(fi)
      pr <- agri_np_predict(fi,newdata)
      if(is.matrix(pr) || length(pr)!=nrow(newdata) || any(!is.finite(pr))) .agri_stop("Invalid imputed prediction target.")
      as.numeric(pr)
    },numeric(nrow(newdata)))
    rowMeans(matrix(q,nrow=nrow(newdata)))
  }
  point <- .seed_eval(seed,estimate(d))
  plan <- .agri_boot_plan(d,"cases")
  ans <- .sb_run(point,function() estimate(d[.agri_boot_draw(plan)$indices,,drop=FALSE]),newdata,
    "independent rows only; resample incomplete data before imputation",B,level,seed,parallel,min_valid,keep_replicates)
  ans$m <- m; ans$missing <- colSums(is.na(d))
  ans$inference_status <- "Exploratory percentile intervals; assumes independent rows and adequate imputation model (e.g. MAR); finite-m variability included. Not for blocks, repeated measures or MNAR."
  ans
}
