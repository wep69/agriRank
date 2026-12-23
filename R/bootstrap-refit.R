# Replay regression settings from the fitted object, not caller expressions.
# Additional engine arguments with unknown row alignment must not be recycled.
.np_refit_args <- function(object, data, indices, override = list()) {
  if (!inherits(object, "agri_np_reg_fit")) .agri_stop("Invalid regression fit for replay.")
  n <- nrow(object$data)
  if (!is.data.frame(data) || nrow(data) != length(indices) || anyNA(indices) ||
      any(indices != floor(indices) | indices < 1 | indices > n))
    .agri_stop("Refit rows are not aligned with source indices.")
  s <- object$settings %||% list()
  if (is.null(s$backend_args)) {
    extra <- setdiff(names(as.list(object$call)[-1L]), names(formals(agri_np_regression)))
    if (length(extra)) .agri_stop("Legacy fit has unrecoverable backend arguments; refit the original model first.")
  }
  dots <- s$backend_args %||% list()
  if (length(dots) && (is.null(names(dots)) || anyNA(names(dots)) || any(!nzchar(names(dots))) || anyDuplicated(names(dots))))
    .agri_stop("Refit requires uniquely named backend arguments.")
  # Explicit whitelist for scalar, row-invariant backend controls. More complex
  # engine options require an adapter rather than guessing their row semantics.
  safe <- c("spar", "df", "lambda", "tol", "cv", "all.knots", "nknots", "iterations", "normalize", "surface", "statistics", "trace.hat", "cell", "optimizer", "select", "gamma", "scale", "maxit", "trace", "n.iter")
  ok <- vapply(dots, function(v) is.null(v) || (is.atomic(v) && is.null(dim(v)) && length(v) == 1L), logical(1))
  if (length(dots) && (any(!names(dots) %in% safe) || any(!ok)))
    .agri_stop("Refit has unsupported backend arguments; a row-alignment adapter is required.")
  args <- list(formula = object$formula, data = data, method = object$method,
    tau = object$tau, family = object$family, shape = object$shape,
    weights = .agri_boot_observation_weights(object$weights, indices, n),
    block = object$block, block_effect = object$block_effect %||% s$block_effect %||% "fixed",
    spatial = object$spatial %||% s$spatial %||% "none", coords = object$coords %||% s$coords,
    na_action = "fail", span = s$span, degree = s$degree, k = s$k,
    gam_structure = s$gam_structure %||% "additive", kernel_regtype = s$kernel_regtype %||% "ll",
    bwmethod = s$bwmethod, predictor_support = if (length(object$integer_support)) "custom_integer" else "continuous",
    integer_predictor = object$integer_predictor, integer_values = object$integer_support,
    integer_kernel = s$integer_kernel %||% "wangvanryzin",
    integer_base_method = object$base_method %||% s$integer_base_method %||% "gam")
  if (length(override)) {
    if (is.null(names(override)) || any(!nzchar(names(override))) || anyDuplicated(names(override)) ||
        any(!names(override) %in% names(args))) .agri_stop("Invalid refit override.")
    if ("method" %in% names(override) && !identical(override$method, object$method) && length(dots))
      .agri_stop("Changing backend requires explicit reconstruction of additional arguments.")
    args[names(override)] <- override
  }
  c(args[!vapply(args, is.null, logical(1))], dots)
}

.np_refit_rows <- function(object, data, indices, override = list()) {
  do.call(agri_np_regression, .np_refit_args(object, data, indices, override))
}
