# Nonparametric and semiparametric regression -----------------------------

.np_method_choices <- c(
  "auto", "theil_sen", "siegel", "quantile", "loess",
  "smoothing_spline", "kernel", "gam", "scam", "cobs", "isotonic",
  "discrete_kernel", "unimodal_isotonic", "umbrella", "integer_grid",
  "smooth_quantile"
)


.integerish <- function(x, tol = 1e-8) {
  is.numeric(x) && all(is.na(x) | (is.finite(x) & abs(x - round(x)) <= tol))
}

.integer_support_values <- function(data, predictor,
                                    mode = c("observed_integer", "integer_range", "custom_integer"),
                                    integer_range = NULL, integer_values = NULL) {
  mode <- match.arg(mode)
  x <- data[[predictor]]
  if (!is.numeric(x) || !.integerish(x))
    .agri_stop("Integer-support regression requires a numeric predictor containing only integer values.")
  observed <- sort(unique(as.integer(round(x[is.finite(x)]))))
  if (!length(observed)) .agri_stop("No finite integer predictor values are available.")
  support <- switch(mode,
    observed_integer = observed,
    integer_range = {
      rr <- integer_range %||% range(observed)
      if (length(rr) != 2L || !all(is.finite(rr)) || !.integerish(as.numeric(rr)))
        .agri_stop("`integer_range` must contain two finite integer bounds.")
      rr <- sort(as.integer(round(rr)))
      seq.int(rr[1L], rr[2L])
    },
    custom_integer = {
      if (is.null(integer_values) || !length(integer_values))
        .agri_stop("`integer_values` must be supplied when predictor_support = 'custom_integer'.")
      if (!is.numeric(integer_values) || !.integerish(integer_values))
        .agri_stop("`integer_values` must contain only finite integer values.")
      sort(unique(as.integer(round(integer_values))))
    }
  )
  if (!all(observed %in% support))
    .agri_stop("The declared integer support does not contain every observed predictor value.")
  list(values = support, observed = observed, mode = mode)
}

.integer_prediction_grid <- function(object, fixed = list(), support = NULL) {
  if (is.null(object$integer_support) || !length(object$integer_support))
    .agri_stop("The fitted object does not define an integer decision support.")
  predictor <- object$integer_predictor %||% object$primary_predictor
  vals <- support %||% object$integer_support
  if (!all(vals %in% object$integer_support))
    .agri_stop("Requested prediction values must belong to the fitted integer support.")
  # Field coordinates are nuisance terms, not predictors, but they are in the
  # model formula, so a prediction grid must carry them or the backend fails on
  # an unresolved symbol. They are held at their reference value, which means
  # the curve is reported for a plot of average position.
  vars <- unique(c(object$predictors, object$block %||% character(),
                   object$coords %||% character()))
  n <- length(vals)
  out <- as.data.frame(setNames(lapply(vars, function(v) rep(.np_reference_value(object$data[[v]]), n)), vars),
                       stringsAsFactors = FALSE)
  for (v in vars) {
    if (is.factor(object$data[[v]])) out[[v]] <- factor(out[[v]], levels = levels(object$data[[v]]))
  }
  out[[predictor]] <- as.integer(vals)
  if (length(fixed)) {
    bad <- setdiff(names(fixed), names(out))
    if (length(bad)) .agri_stop("Unknown fixed prediction variable(s): ", paste(bad, collapse = ", "))
    for (v in names(fixed)) {
      val <- fixed[[v]]
      if (is.factor(object$data[[v]])) out[[v]] <- factor(rep(val, n), levels = levels(object$data[[v]]))
      else out[[v]] <- rep(val, n)
    }
  }
  out
}

.integer_validate_newdata <- function(object, newdata) {
  if (is.null(object$integer_support) || !length(object$integer_support)) return(newdata)
  predictor <- object$integer_predictor %||% object$primary_predictor
  if (!predictor %in% names(newdata))
    .agri_stop("New data must contain the integer predictor `", predictor, "`.")
  x <- newdata[[predictor]]
  if (!is.numeric(x) || !.integerish(x))
    .agri_stop("Predictions for an integer-support fit are restricted to integer predictor values.")
  xi <- as.integer(round(x))
  bad <- sort(unique(xi[!xi %in% object$integer_support]))
  if (length(bad))
    .agri_stop("Prediction requested outside the admissible integer support: ", paste(bad, collapse = ", "), ".")
  newdata[[predictor]] <- xi
  newdata
}

.integer_engine_newdata <- function(object, newdata) {
  z <- .integer_validate_newdata(object, newdata)
  if (identical(object$method, "discrete_kernel")) {
    predictor <- object$integer_predictor %||% object$primary_predictor
    z[[predictor]] <- ordered(as.character(z[[predictor]]),
                              levels = as.character(object$integer_support))
  }
  z
}

.aggregate_integer_response <- function(data, predictor, response, weights = NULL) {
  x <- as.integer(round(data[[predictor]]))
  y <- data[[response]]
  w <- weights %||% rep(1, length(y))
  sp <- split(seq_along(x), x)
  xx <- as.integer(names(sp))
  yy <- vapply(sp, function(ii) stats::weighted.mean(y[ii], w[ii]), numeric(1))
  ww <- vapply(sp, function(ii) sum(w[ii]), numeric(1))
  ord <- order(xx)
  data.frame(x = xx[ord], y = yy[ord], w = ww[ord], row.names = NULL)
}

.np_umbrella_formula <- function(formula, primary, block = NULL) {
  response <- .response_names(formula)[1L]
  predictors <- setdiff(.predictor_names(formula), primary)
  parts <- c(sprintf("umbrella(%s)", primary), predictors, block %||% character())
  stats::as.formula(paste(response, "~", paste(unique(parts), collapse = " + ")),
                    env = asNamespace("cgam"))
}

.np_simple_formula <- function(formula) {
  tl <- .term_labels(formula)
  length(tl) > 0L && all(grepl("^[.A-Za-z][.A-Za-z0-9_]*$", tl))
}

.np_append_terms <- function(formula, terms) {
  terms <- unique(terms[nzchar(terms)])
  if (!length(terms)) return(formula)
  lhs <- paste(deparse(formula[[2L]]), collapse = "")
  rhs0 <- paste(deparse(formula[[3L]]), collapse = "")
  existing <- all.vars(formula[[3L]])
  add <- setdiff(terms, existing)
  if (!length(add)) return(formula)
  stats::as.formula(paste(lhs, "~", paste(c(rhs0, add), collapse = " + ")), env = environment(formula))
}

# How the declared block enters the linear predictor.
#
# "fixed" estimates one free effect per block. That is the classical choice and
# it assumes nothing about how blocks relate to each other, but the effects are
# only defined for the blocks that were observed, so nothing can be predicted
# for a new field or a new year.
#
# "shrunk" replaces those free effects by a penalized term. Block effects are
# pulled towards their common mean by an amount the data choose, which is what
# makes prediction into an unobserved block possible at all. The price is a
# working assumption about how blocks vary. It is a nuisance-structure choice,
# not a parametric claim about the response curve, and the curve itself remains
# nonparametric. Inference for the curve should still come from the package's
# resampling and conformal tools rather than from the mixed-model asymptotics.
.np_block_term <- function(block, effect = "fixed") {
  if (is.null(block) || !length(block)) return(NULL)
  if (identical(effect, "fixed")) return(block)
  sprintf("s(%s, bs=\"re\")", block)
}

# Nuisance terms for field position.
#
# Blocking is a coarse instrument. It was invented for a field whose fertility
# varies in patches the size of a block, and it does nothing about a gradient
# that runs continuously across the trial, which is the common case: a slope, an
# old road, a drainage line. The residual then carries structure that the block
# cannot absorb, precision is lost, and treatment comparisons that happen to lie
# along the gradient are biased.
#
# Two devices, both nuisance rather than scientific terms, and both estimated
# jointly with the response curve rather than in a first pass:
#
#   smooth_xy  a two-dimensional thin-plate smooth of the coordinates,
#              s(row, col). It absorbs a continuous trend of any orientation and
#              costs the effective degrees of freedom that mgcv selects for it.
#   row_col    additive row and column factors. Cheaper, discrete, and the right
#              choice when the layout is a lattice and the trend is thought to
#              follow it.
#
# The basis dimension of the smooth is capped by the number of distinct
# positions, because a trial with six rows cannot support a rich surface.
.np_spatial_terms <- function(spatial, coords, data, k = 10L) {
  if (is.null(spatial) || identical(spatial, "none")) return(NULL)
  if (length(coords) != 2L)
    .agri_stop("`coords` must name exactly two position variables, the row and ",
               "the column of the plot in the field layout.")
  .check_vars(coords, data)
  if (identical(spatial, "row_col")) {
    return(vapply(coords, function(v) {
      if (is.factor(data[[v]])) v else sprintf("factor(%s)", v)
    }, character(1), USE.NAMES = FALSE))
  }
  # smooth_xy
  bad <- coords[!vapply(data[coords], is.numeric, logical(1))]
  if (length(bad))
    .agri_stop("`spatial = \"smooth_xy\"` needs numeric coordinates; `",
               paste(bad, collapse = "`, `"),
               "` is not numeric. Either supply the position as a number or ",
               "use `spatial = \"row_col\"`, which treats the layout as a ",
               "lattice of factors.")
  nu <- prod(vapply(coords, function(v)
    length(unique(data[[v]][is.finite(data[[v]])])), integer(1)))
  kk <- min(as.integer(k) * 3L, max(3L, nu - 1L))
  if (kk < 5L)
    .agri_stop("A two-dimensional field trend needs more distinct positions ",
               "than this layout has (", nu, " combinations of `",
               coords[1L], "` and `", coords[2L], "`). Use ",
               "`spatial = \"row_col\"`, or rely on the block alone.")
  sprintf("s(%s, %s, k=%d)", coords[1L], coords[2L], kk)
}

.np_auto_gam_formula <- function(formula, data, block = NULL, k = 10L,
                                 structure = c("additive", "tensor", "varying")) {
  structure <- match.arg(structure)
  if (!.np_simple_formula(formula) || attr(stats::terms(formula),"intercept")!=1L) return(.np_append_terms(formula, block %||% character()))
  response <- .response_names(formula)[1L]
  predictors <- .predictor_names(formula)
  nums <- predictors[vapply(data[predictors], is.numeric, logical(1))]
  cats <- setdiff(predictors, nums)
  if (identical(structure, "varying")) {
    # One smooth per level of the qualitative predictor, so the *shape* of the
    # response may differ between cultivars, seasons or sites, not merely its
    # height. An additive adjustment cannot express that: it forces parallel
    # curves and therefore a single common optimum.
    if (!length(nums))
      .agri_stop("`gam_structure = \"varying\"` needs a numeric predictor ",
                 "whose curve is allowed to vary.")
    if (!length(cats))
      .agri_stop("`gam_structure = \"varying\"` needs a qualitative predictor ",
                 "across whose levels the curve is allowed to vary.")
    if (length(cats) > 1L)
      .agri_stop("`gam_structure = \"varying\"` currently supports one ",
                 "qualitative predictor. Combine the factors into a single ",
                 "one if the intention is a curve per combination.")
    f <- cats[1L]
    fac <- data[[f]]
    if (!is.factor(fac))
      .agri_stop("`", f, "` must be a factor for a curve to be fitted per level.")
    # The basis dimension is limited by the level with the fewest distinct
    # predictor values, not by the whole data set.
    kmin <- min(vapply(split(data[[nums[1L]]], fac), function(v)
      length(unique(v[is.finite(v)])), integer(1)))
    kv <- min(as.integer(k), kmin - 1L)
    if (kv < 3L)
      .agri_stop("At least four distinct values of `", nums[1L], "` are needed ",
                 "within every level of `", f, "` to fit a separate curve. ",
                 "The sparsest level has ", kmin, ".")
    parts <- c(f,
               sprintf("s(%s, by=%s, k=%d)", nums[1L], f, kv),
               if (length(nums) > 1L)
                 vapply(nums[-1L], function(v) {
                   kk <- min(as.integer(k),
                             length(unique(data[[v]][is.finite(data[[v]])])) - 1L)
                   if (kk < 3L) v else sprintf("s(%s, k=%d)", v, kk)
                 }, character(1)) else character())
    parts <- unique(c(parts, block %||% character()))
    return(stats::as.formula(paste(response, "~", paste(parts, collapse = " + ")),
                             env = environment(formula)))
  }
  if (identical(structure, "tensor") && length(nums) >= 2L) {
    kt <- max(3L, min(as.integer(k), floor(sqrt(max(9, nrow(data) / 2)))))
    kk <- paste(rep(kt, 2L), collapse = ",")
    parts <- c(sprintf("te(%s, k=c(%s))", paste(nums[1:2], collapse = ","), kk),
               if (length(nums) > 2L) vapply(nums[-(1:2)], function(v) sprintf("s(%s, k=%d)", v, as.integer(k)), character(1)) else character(),
               cats)
  } else {
    # The thin-plate basis dimension cannot exceed the number of unique
    # covariate values, which is a real constraint for designed experiments
    # with few quantitative levels.
    parts <- vapply(predictors, function(v) {
      if (!is.numeric(data[[v]])) return(v)
      kv <- min(as.integer(k), length(unique(data[[v]][is.finite(data[[v]])])) - 1L)
      if (kv < 3L) return(v)
      sprintf("s(%s, k=%d)", v, kv)
    }, character(1))
  }
  parts <- unique(c(parts, block %||% character()))
  stats::as.formula(paste(response, "~", paste(parts, collapse = " + ")), env = environment(formula))
}

.np_scam_basis <- function(shape) {
  switch(shape,
    increasing = "mpi",
    decreasing = "mpd",
    convex = "cx",
    concave = "cv",
    increasing_convex = "micx",
    increasing_concave = "micv",
    decreasing_convex = "mdcx",
    decreasing_concave = "mdcv",
    .agri_stop("Unsupported SCAM shape constraint: ", shape)
  )
}

.np_scam_formula <- function(formula, data, primary, shape, block = NULL, k = 10L) {
  if (identical(shape, "none")) .agri_stop("`method = 'scam'` requires an explicit shape constraint.")
  response <- .response_names(formula)[1L]
  predictors <- setdiff(.predictor_names(formula), primary)
  bs <- .np_scam_basis(shape)
  kp <- min(as.integer(k), length(unique(data[[primary]]))-1L)
  if(kp<3L) .agri_stop("SCAM needs at least four distinct focal predictor values.")
  smooth <- sprintf("s(%s, bs='%s', k=%d)", primary, bs, kp)
  other <- vapply(predictors, function(v) {
    if (!is.numeric(data[[v]])) return(v)
    kv <- min(as.integer(k),length(unique(data[[v]]))-1L)
    if(kv<3L) v else sprintf("s(%s, k=%d)",v,kv)
  }, character(1))
  parts <- unique(c(smooth, other, block %||% character()))
  stats::as.formula(paste(response, "~", paste(parts, collapse = " + ")), env = environment(formula))
}

.np_cobs_constraint <- function(shape) {
  switch(shape,
    none = "none",
    increasing = "increase",
    decreasing = "decrease",
    convex = "convex",
    concave = "concave",
    .agri_stop("COBS currently supports shape = none, increasing, decreasing, convex, or concave in agriRank.")
  )
}

.np_reference_value <- function(x) {
  if (is.numeric(x)) stats::median(x, na.rm = TRUE)
  else if (is.factor(x)) {
    observed <- levels(droplevels(x))
    if (length(observed)) observed[1L] else levels(x)[1L]
  }
  else if (is.logical(x)) FALSE
  else {
    tab <- sort(table(x), decreasing = TRUE)
    if (!length(tab)) NA else names(tab)[1L]
  }
}

.np_prediction_grid <- function(object, predictor = NULL, n = 200L, fixed = list(), range = NULL) {
  if (!is.null(object$integer_support) && length(object$integer_support)) {
    predictor <- predictor %||% object$integer_predictor %||% object$primary_predictor
    if (!is.null(range)) {
      if (length(range) != 2L || !all(is.finite(range))) .agri_stop("`range` must contain two finite limits.")
      keep <- object$integer_support >= min(range) & object$integer_support <= max(range)
      vals <- object$integer_support[keep]
      if (!length(vals)) .agri_stop("No admissible integer values fall within the requested range.")
      return(.integer_prediction_grid(object, fixed = fixed, support = vals))
    }
    return(.integer_prediction_grid(object, fixed = fixed))
  }
  dat <- object$data
  numeric_predictors <- object$numeric_predictors
  predictor <- predictor %||% object$primary_predictor %||% numeric_predictors[1L]
  if (is.null(predictor) || !predictor %in% names(dat) || !is.numeric(dat[[predictor]])) {
    .agri_stop("A numeric focal predictor is required to build a prediction grid.")
  }
  xr <- range %||% base::range(dat[[predictor]], na.rm = TRUE)
  if (length(xr) != 2L || !all(is.finite(xr))) .agri_stop("Cannot determine a finite predictor range.")
  # Field coordinates are nuisance terms, not predictors, but they are in the
  # model formula, so a prediction grid must carry them or the backend fails on
  # an unresolved symbol. They are held at their reference value, which means
  # the curve is reported for a plot of average position.
  vars <- unique(c(object$predictors, object$block %||% character(),
                   object$coords %||% character()))
  out <- as.data.frame(setNames(lapply(vars, function(v) rep(.np_reference_value(dat[[v]]), n)), vars), stringsAsFactors = FALSE)
  for (v in vars) {
    if (is.factor(dat[[v]])) out[[v]] <- factor(out[[v]], levels = levels(dat[[v]]))
  }
  out[[predictor]] <- seq(xr[1L], xr[2L], length.out = n)
  if (length(fixed)) {
    bad <- setdiff(names(fixed), names(out))
    if (length(bad)) .agri_stop("Unknown fixed prediction variable(s): ", paste(bad, collapse = ", "))
    for (v in names(fixed)) {
      val <- fixed[[v]]
      if (is.factor(dat[[v]])) out[[v]] <- factor(rep(val, n), levels = levels(dat[[v]]))
      else out[[v]] <- rep(val, n)
    }
  }
  out
}

.np_metrics <- function(observed, predicted) {
  ok <- is.finite(observed) & is.finite(predicted)
  if (!any(ok)) return(data.frame(n = 0L, RMSE = NA_real_, MAE = NA_real_, MedAE = NA_real_, bias = NA_real_, Spearman = NA_real_))
  y <- observed[ok]; p <- predicted[ok]; e <- y - p
  data.frame(
    n = length(y),
    RMSE = sqrt(mean(e^2)),
    MAE = mean(abs(e)),
    MedAE = stats::median(abs(e)),
    bias = mean(e),
    Spearman = suppressWarnings(stats::cor(y, p, method = "spearman")),
    row.names = NULL
  )
}

.np_engine_predict <- function(object, newdata, se.fit = FALSE, level = 0.95) {
  method <- object$method
  eng <- object$engine
  primary <- object$primary_predictor
  if (method %in% c("theil_sen", "siegel", "quantile", "loess")) {
    z <- stats::predict(eng, newdata = newdata)
    if (is.matrix(z) && ncol(z) > 1L) return(z)
    return(as.numeric(z))
  }
  if (method == "smoothing_spline") {
    return(as.numeric(stats::predict(eng, x = newdata[[primary]])$y))
  }
  if (method == "kernel") {
    return(as.numeric(stats::predict(eng, newdata = newdata)))
  }
  if (method == "discrete_kernel") {
    nd <- .integer_engine_newdata(object, newdata)
    return(as.numeric(stats::predict(eng, newdata = nd)))
  }
  if (method == "unimodal_isotonic") {
    predictor <- object$integer_predictor %||% primary
    xx <- newdata[[predictor]]
    return(as.numeric(stats::approx(eng$x, eng$y, xout = xx, method = "constant",
                                    f = 0, rule = 2, ties = "ordered")$y))
  }
  if (method == "umbrella") {
    # The fit used a centered predictor (see the umbrella branch of
    # agri_np_regression); prediction grids must be shifted the same way.
    nd <- newdata
    if (!is.null(object$umbrella_center))
      nd[[primary]] <- nd[[primary]] - object$umbrella_center
    # cgam renamed the prediction data argument from `newData` to `newdata`;
    # dispatch on whichever formal the installed version exposes.
    cgam_int <- if (se.fit) "confidence" else "none"
    z <- tryCatch(
      stats::predict(eng, newdata = nd, interval = cgam_int, level = level),
      error = function(e)
        stats::predict(eng, newData = nd, interval = cgam_int, level = level)
    )
    if (is.list(z) && !is.null(z$fit)) {
      if (!se.fit) return(as.numeric(z$fit))
      return(data.frame(fit = as.numeric(z$fit),
                        lower = as.numeric(z$lower),
                        upper = as.numeric(z$upper)))
    }
    return(as.numeric(z))
  }
  if (method == "integer_grid") {
    return(.np_engine_predict(object$base_fit, newdata, se.fit = se.fit, level = level))
  }
  if (method %in% c("gam", "scam", "smooth_quantile")) {
    if (!se.fit) return(as.numeric(stats::predict(eng, newdata = newdata, type = "response")))
    pp <- stats::predict(eng, newdata = newdata, type = "link", se.fit = TRUE)
    crit <- stats::qnorm(1 - (1 - level) / 2)
    eta <- as.numeric(pp$fit); se <- as.numeric(pp$se.fit)
    fam <- object$family
    inv <- fam$linkinv
    data.frame(
      fit = inv(eta),
      lower = inv(eta - crit * se),
      upper = inv(eta + crit * se)
    )
  } else if (method == "cobs") {
    z <- stats::predict(eng, z = newdata[[primary]], interval = if (se.fit) "confidence" else "none", level = level)
    if (is.matrix(z)) {
      if (!se.fit) return(as.numeric(z[, if ("fit" %in% colnames(z)) "fit" else 2L]))
      cn <- colnames(z)
      fit_col <- if ("fit" %in% cn) "fit" else cn[2L]
      lo_col <- grep("ci.lo|lower", cn, value = TRUE)[1L]
      hi_col <- grep("ci.up|upper", cn, value = TRUE)[1L]
      return(data.frame(fit = as.numeric(z[, fit_col]), lower = as.numeric(z[, lo_col]), upper = as.numeric(z[, hi_col])))
    }
    as.numeric(z)
  } else if (method == "isotonic") {
    as.numeric(stats::approx(eng$x, eng$yf, xout = newdata[[primary]], rule = 2, ties = "ordered")$y * object$isotonic_sign)
  } else .agri_stop("Prediction is not implemented for method `", method, "`.")
}

#' Fit nonparametric, rank-robust and semiparametric regression models
#'
#' @description
#' Fits a unified regression workflow for agronomic continuous gradients such as
#' dose, salinity, temperature, time, soil properties, or environmental indices.
#' Strictly nonparametric engines (LOESS, smoothing splines, kernel regression,
#' isotonic regression and constrained quantile splines) are separated from
#' rank-robust or semiparametric companions (Theil-Sen/Siegel, quantile
#' regression, GAM and SCAM). The selected engine is always retained in the
#' returned object.
#'
#' @param formula Regression formula or an `agri_design` object with one response.
#' @param data Data frame. May be omitted when `formula` is an `agri_design` object.
#' @param method Regression engine. `auto` uses only structural information,
#'   never response p-values, to select an admissible method.
#' @param tau Quantile for quantile or COBS regression.
#' @param family Family for GAM/SCAM.
#' @param shape Optional shape constraint.
#' @param block Optional agronomic block variable. It is retained as an
#'   adjustment factor for engines that support multivariable adjustment.
#' @param block_effect How the declared block enters the model. `"fixed"`, the
#'   default, estimates one free effect per block and assumes nothing about how
#'   blocks relate to each other, but those effects exist only for the blocks
#'   that were observed. `"shrunk"` replaces them by a penalized term whose
#'   effects are pulled towards their common mean by an amount the data choose,
#'   which is what makes prediction into an unobserved field or year possible.
#'   Available for `method = "gam"` and `method = "scam"`. The response curve
#'   stays nonparametric either way; this argument concerns only the nuisance
#'   structure. See [agri_np_block_effects()] for the comparison, and
#'   [agri_np_conformal()] with `scope = "new_block"` for the assumption-free
#'   route to the same prediction.
#' @param weights Optional numeric observation weights.
#' @param na_action Missing-data handling for response, modeled predictors, block, and weights. The default `fail` prevents silent row deletion; `complete` explicitly uses complete rows and records the omission count.
#' @param span LOESS span.
#' @param degree LOESS or COBS polynomial degree where applicable.
#' @param k Basis dimension for GAM/SCAM automatic smooths.
#' @param gam_structure Shape of the automatically generated GAM formula.
#'   `"additive"` fits one smooth per numeric predictor and adjusts additively
#'   for qualitative ones, which forces the curves of different levels to be
#'   parallel. `"tensor"` fits a tensor-product smooth over the first two
#'   numeric predictors, for a response surface. `"varying"` fits one smooth of
#'   the focal numeric predictor per level of a single qualitative predictor, so
#'   the *shape* of the response may differ between cultivars, seasons or sites
#'   and each level can have its own optimum. Use `"varying"` before comparing
#'   optima with [agri_np_optimum_test()], because parallel curves share one
#'   optimum by construction.
#' @param kernel_regtype Local-linear (`ll`) or local-constant (`lc`) kernel regression for the `np` engine.
#' @param bwmethod Bandwidth-selection method passed to `np::npregbw()`.
#' @param predictor_support Decision support for integer-predictor methods. `observed_integer`
#'   permits only integer values actually evaluated; `integer_range` permits every
#'   integer in a declared or observed range; `custom_integer` uses `integer_values`.
#' @param integer_predictor Optional name of the integer-valued focal predictor.
#' @param integer_range Two integer bounds used with `predictor_support = "integer_range"`.
#' @param integer_values Explicit admissible values used with `predictor_support = "custom_integer"`.
#' @param integer_kernel Ordered-data kernel used by `method = "discrete_kernel"`.
#' @param integer_base_method Continuous/flexible backend fitted by `method = "integer_grid"`;
#'   all public predictions and decisions are subsequently restricted to the integer support.
#' @param ... Additional arguments passed to the selected backend.
#' @export
agri_np_regression <- function(formula, data = NULL,
                               method = c("auto", "theil_sen", "siegel", "quantile", "loess",
                                          "smoothing_spline", "kernel", "gam", "scam", "cobs", "isotonic",
                                          "discrete_kernel", "unimodal_isotonic", "umbrella", "integer_grid",
                                          "smooth_quantile"),
                               tau = 0.5,
                               family = stats::gaussian(),
                               shape = c("none", "increasing", "decreasing", "convex", "concave",
                                         "increasing_convex", "increasing_concave",
                                         "decreasing_convex", "decreasing_concave"),
                               block = NULL, block_effect = c("fixed", "shrunk"),
                               spatial = c("none", "smooth_xy", "row_col"),
                               coords = NULL,
                               weights = NULL,
                               na_action = c("fail", "complete"),
                               span = 0.75, degree = 2L, k = 10L,
                               gam_structure = c("additive", "tensor", "varying"),
                               kernel_regtype = c("ll", "lc"),
                               bwmethod = "cv.aic",
                               predictor_support = c("continuous", "observed_integer", "integer_range", "custom_integer"),
                               integer_predictor = NULL,
                               integer_range = NULL,
                               integer_values = NULL,
                               integer_kernel = c("wangvanryzin", "liracine"),
                               integer_base_method = c("gam", "scam", "kernel", "quantile", "loess", "smoothing_spline", "cobs"),
                               ...) {
  design_object <- NULL
  design_block <- NULL
  design_quantitative <- NULL
  if (inherits(formula, "agri_design")) {
    design_object <- formula
    if (length(design_object$response) != 1L) .agri_stop("Regression from `agri_design` requires exactly one response.")
    data <- design_object$data
    formula <- design_object$formula
    design_block <- design_object$block
    design_quantitative <- design_object$quantitative
    if (design_object$design %in% c("repeated", "longitudinal") && length(design_object$subject))
      .agri_stop("Regression from a repeated/longitudinal agri_design is not yet routed automatically because subject dependence must be represented explicitly. Fit a subject-aware model outside this module or use the dedicated agriRank repeated-measures workflow until a validated GAMM adapter is added.")
  }
  if (!inherits(formula, "formula")) .agri_stop("`formula` must be a formula or agri_design object.")
  if (is.null(data)) .agri_stop("`data` is required unless an agri_design object is supplied.")
  if (!is.data.frame(data)) data <- as.data.frame(data)
  method <- match.arg(method)
  shape <- match.arg(shape)
  na_action <- match.arg(na_action)
  gam_structure <- match.arg(gam_structure)
  block_effect <- match.arg(block_effect)
  if (identical(block_effect, "shrunk") &&
      !method %in% c("auto", "gam", "scam", "smooth_quantile", "integer_grid"))
    .agri_stop("`block_effect = \"shrunk\"` needs an engine that can carry a ",
               "penalized term, which here means `method = \"gam\"` or ",
               "`method = \"scam\"`. The engine requested was \"", method,
               "\". Either change the engine or keep the block fixed, which is ",
               "the classical and assumption-free choice.")
  kernel_regtype <- match.arg(kernel_regtype)
  predictor_support <- match.arg(predictor_support)
  integer_kernel <- match.arg(integer_kernel)
  integer_base_method <- match.arg(integer_base_method)
  if (length(formula)!=3L || !is.symbol(formula[[2L]])) .agri_stop("Regression requires a named, untransformed response column; transform explicitly before fitting.")
  response <- .response_names(formula)
  if (length(response) != 1L) .agri_stop("Regression requires exactly one response variable.")
  response <- response[1L]
  predictors <- .predictor_names(formula)
  if (!length(predictors)) .agri_stop("At least one predictor is required.")
  bexpr <- substitute(block)
  .bval_ok <- TRUE
  bval <- tryCatch(block, error = function(e) {.bval_ok <<- FALSE; NULL})
  # A bare symbol that resolves to NULL (e.g. `block = block_nm` in internal
  # recursion) means "no block", and must not be captured as a variable name.
  block_nm <- if (identical(bexpr, quote(NULL)) || (.bval_ok && is.null(bval))) design_block
              else if (is.character(bval)) bval
              else .capture_names(bexpr, names(data))
  if (!length(block_nm)) block_nm <- NULL
  if (length(block_nm) > 1L) .agri_stop("The regression module currently accepts at most one agronomic block variable.")

  spatial <- match.arg(spatial)
  cexpr_sp <- substitute(coords)
  cval_sp <- tryCatch(coords, error = function(e) NULL)
  coord_nm <- if (identical(cexpr_sp, quote(NULL)) || is.null(cval_sp)) NULL
              else if (is.character(cval_sp)) cval_sp
              else .capture_names(cexpr_sp, names(data))
  if (!identical(spatial, "none") && !length(coord_nm))
    .agri_stop("`spatial = \"", spatial, "\"` needs `coords`, the two ",
               "variables giving the position of each plot in the field ",
               "layout, for example `coords = c(\"row\", \"col\")`.")
  if (identical(spatial, "none") && length(coord_nm))
    .agri_warn("`coords` was supplied but `spatial = \"none\"`, so field ",
               "position is not in the model. Set `spatial` to use it.")

  # Only the penalised additive engines can carry a field-trend term. Silently
  # dropping it elsewhere would leave the user believing the trend was removed
  # when it was not, which is worse than refusing.
  if (!identical(spatial, "none") &&
      !method %in% c("auto", "gam", "scam", "smooth_quantile"))
    .agri_stop("`spatial = \"", spatial, "\"` is available for the penalised ",
               "additive engines, `gam`, `scam` and `smooth_quantile`, which ",
               "estimate the field trend jointly with the response curve. ",
               "`", method, "` has no term to carry it, and dropping it ",
               "silently would leave the trend in the residual while the ",
               "output suggested otherwise.")

  .check_vars(unique(c(response, predictors, block_nm, coord_nm)), data)
  dat <- data
  fit_vars <- unique(c(response, predictors, block_nm,
                       if (!identical(spatial, "none")) coord_nm))
  if (anyDuplicated(names(dat))) .agri_stop("Regression data require unique column names.")
  cc <- stats::complete.cases(dat[, fit_vars, drop = FALSE])
  for (v in fit_vars) if (is.numeric(dat[[v]])) cc <- cc & is.finite(dat[[v]])
  if (!is.null(weights)) {
    if (!is.numeric(weights) || !is.null(dim(weights)) || any(weights<0,na.rm=TRUE)) .agri_stop("Weights must be a nonnegative numeric vector.")
    if (length(weights) != nrow(dat)) .agri_stop("`weights` must have one value per input row.")
    cc <- cc & is.finite(weights)
  }
  n_original <- nrow(dat)
  n_omitted <- sum(!cc)
  if (n_omitted > 0L) {
    if (identical(na_action, "fail"))
      .agri_stop(sprintf("Regression data contain %d incomplete/non-finite row(s) among the modeled response, predictors, block, or weights. Use `na_action = 'complete'` only when complete-row analysis is scientifically justified.", n_omitted))
    .agri_warn(sprintf("Regression is using %d complete row(s) and explicitly omitting %d row(s). This is not an imputation or missing-data model.", sum(cc), n_omitted))
    dat <- droplevels(dat[cc, , drop = FALSE])
    if (!is.null(weights)) weights <- weights[cc]
  }
  if (!nrow(dat)) .agri_stop("No complete finite regression rows remain.")
  if (!is.null(weights) && !any(weights>0)) .agri_stop("At least one positive weight is required.")
  if (!is.numeric(dat[[response]]) || !is.null(dim(dat[[response]]))) .agri_stop("Regression response must be a numeric vector.")
  if (length(block_nm)) dat[[block_nm]] <- .safe_factor(dat[[block_nm]])
  numeric_predictors <- predictors[vapply(dat[predictors], is.numeric, logical(1))]
  # Qualitative predictors enter the model as factor adjustment terms. A
  # character column is read as the qualitative variable it is; a factor with
  # fewer than two levels carries no contrast against the response and is
  # refused, because a model-matrix column of zeros would only pretend to
  # estimate it.
  factor_predictors <- setdiff(predictors, numeric_predictors)
  for (v in factor_predictors) {
    if (!is.factor(dat[[v]])) dat[[v]] <- factor(dat[[v]])
    if (nlevels(dat[[v]]) < 2L)
      .agri_stop(sprintf("Qualitative predictor `%s` has fewer than two levels. A qualitative factor needs at least two levels to contrast against the response; check its coding or remove it from the formula.", v))
  }
  dq <- intersect(design_quantitative %||% character(), numeric_predictors)
  if (!is.null(integer_predictor)) {
    integer_predictor <- as.character(integer_predictor)[1L]
    if (!integer_predictor %in% predictors) .agri_stop("`integer_predictor` must be one of the modeled predictors.")
    if (!is.numeric(dat[[integer_predictor]])) .agri_stop("`integer_predictor` must be numeric before integer-support encoding.")
    primary <- integer_predictor
  } else {
    primary <- if (length(dq)) dq[1L] else if (length(numeric_predictors)) numeric_predictors[1L] else NULL
  }
  fam <- if (is.function(family)) family() else family
  if (!is.list(fam) || !is.character(fam$family) || length(fam$family)!=1L || !is.character(fam$link) || length(fam$link)!=1L)
    .agri_stop("Invalid regression family.")

  integer_methods <- c("discrete_kernel", "unimodal_isotonic", "umbrella", "integer_grid")
  integer_info <- NULL
  if (method %in% integer_methods) {
    if (is.null(primary)) .agri_stop("Integer-support regression requires a numeric focal predictor.")
    if (identical(predictor_support, "continuous")) predictor_support <- "observed_integer"
    integer_info <- .integer_support_values(dat, primary, mode = predictor_support,
                                            integer_range = integer_range,
                                            integer_values = integer_values)
  } else if (!identical(predictor_support, "continuous")) {
    if (is.null(primary)) .agri_stop("An integer decision support requires a numeric focal predictor.")
    integer_info <- .integer_support_values(dat, primary, mode = predictor_support,
                                            integer_range = integer_range,
                                            integer_values = integer_values)
  }

  if (identical(method, "auto")) {
    if (!identical(shape, "none")) {
      if (requireNamespace("scam", quietly = TRUE) && !is.null(primary)) method <- "scam"
      else if (length(numeric_predictors) == 1L && requireNamespace("cobs", quietly = TRUE) && shape %in% c("increasing","decreasing","convex","concave")) method <- "cobs"
      else if (length(numeric_predictors) == 1L && shape %in% c("increasing","decreasing")) method <- "isotonic"
      else .agri_stop("No installed automatic engine can honor the requested shape constraint.")
    } else if (!identical(fam$family, "gaussian")) {
      if (requireNamespace("mgcv", quietly = TRUE)) method <- "gam" else .agri_stop("A non-Gaussian automatic regression requires `mgcv`.")
    } else if (length(predictors) == 1L && length(numeric_predictors) == 1L && !length(block_nm)) {
      method <- "smoothing_spline"
    } else if (requireNamespace("mgcv", quietly = TRUE)) method <- "gam"
    else if (requireNamespace("np", quietly = TRUE)) method <- "kernel"
    else .agri_stop("Install `mgcv` or `np`, or select an explicit regression method.")
  }

  if ((!identical(fam$family,"gaussian") || !identical(fam$link,"identity")) &&
      !method %in% c("gam","scam","umbrella","integer_grid")) .agri_stop("Selected engine does not implement this family/link.")
  if (method %in% c("quantile","cobs") &&
      (!is.numeric(tau) || length(tau)!=1L || !is.finite(tau) || tau<=0 || tau>=1))
    .agri_stop("Supply a single tau strictly between zero and one; use agri_np_quantile_curves for several quantiles.")
  if(method %in% c("gam","scam","smooth_quantile") && (!is.numeric(k)||length(k)!=1L||!is.finite(k)||k!=floor(k)||k<3L)) .agri_stop("Basis dimension k must be an integer >= 3.")
  rebuilding <- c("theil_sen","siegel","smoothing_spline","cobs","isotonic","unimodal_isotonic","umbrella","scam")
  if (method %in% rebuilding && (!.np_simple_formula(formula) || attr(stats::terms(formula),"intercept")!=1L))
    .agri_stop("Selected engine rebuilds its formula and cannot preserve transformations, interactions or an omitted intercept; specify a supported formula.")
  one_numeric <- length(predictors) == 1L && length(numeric_predictors) == 1L
  # A curve-only engine has no adjustment term in which a qualitative factor
  # could live. Refusing it by name keeps the factor from being silently
  # dropped or from entering a smoother that would ignore it.
  no_factor_methods <- c("theil_sen", "siegel", "smoothing_spline", "cobs",
                         "isotonic", "unimodal_isotonic", "loess")
  if (length(factor_predictors) && method %in% no_factor_methods)
    .agri_stop(sprintf("Method `%s` does not adjust for qualitative predictors in agriRank; it cannot retain %s. Use quantile, kernel, GAM or SCAM, which keep a factor as an adjustment term, or analyze the factor with the designed-experiment workflow.",
                       method, paste(sprintf("`%s`", factor_predictors), collapse = ", ")))
  if (!identical(shape, "none") && !method %in% c("scam", "cobs", "isotonic", "integer_grid"))
    .agri_stop("A shape constraint is only implemented by SCAM, COBS, isotonic regression, integer-grid wrappers, or `method = 'auto'`. Do not declare a shape that the selected engine will ignore.")
  if (identical(method, "umbrella") && !identical(shape, "none"))
    .agri_stop("`method = 'umbrella'` already imposes an increase-then-decrease order; leave `shape = 'none'`.")
  if (identical(method, "isotonic") && identical(shape, "none"))
    .agri_stop("Isotonic regression requires an explicit scientific direction: `shape = 'increasing'` or `shape = 'decreasing'`.")
  if (!is.null(weights) && method %in% c("theil_sen", "siegel", "kernel", "isotonic", "discrete_kernel"))
    .agri_stop(sprintf("Observation weights are not implemented by the agriRank `%s` adapter and will not be silently ignored.", method))
  no_block_methods <- c("theil_sen", "siegel", "loess", "smoothing_spline", "cobs", "isotonic", "unimodal_isotonic")
  if (length(block_nm) && method %in% no_block_methods) {
    .agri_stop(sprintf("Method `%s` does not adjust for the declared block in agriRank. Use kernel, quantile, GAM or SCAM, or omit block only when scientifically justified.", method))
  }
  if (method %in% c("theil_sen", "siegel", "smoothing_spline", "cobs", "isotonic", "unimodal_isotonic") && !one_numeric) {
    .agri_stop(sprintf("Method `%s` currently requires exactly one numeric predictor.", method))
  }
  if (method %in% integer_methods && !.integerish(dat[[primary]]))
    .agri_stop("The focal predictor for an integer-support method must contain only integer values.")
  if (method == "loess" && (!is.numeric(span)||length(span)!=1L||!is.finite(span)||span<=0||!is.numeric(degree)||length(degree)!=1L||!degree %in% 0:2)) .agri_stop("LOESS requires positive span and degree 0, 1 or 2.")
  if (method == "smoothing_spline" && length(unique(dat[[primary]][if(is.null(weights)) rep(TRUE,nrow(dat)) else weights>0]))<4L) .agri_stop("Smoothing spline needs at least four distinct positively weighted doses.")
  if (method == "loess" && length(numeric_predictors) != length(predictors)) {
    .agri_stop("LOESS in agriRank currently requires all modeled predictors to be numeric.")
  }

  # Modelling environment: several backends (loess, mgcv, np, cgam, quantreg)
  # rebuild their model frame with `eval(mf, environment(formula))`. When the
  # user formula carries the calling environment, the symbols `dat` and
  # `weights` are looked up there, where `weights` resolves to `stats::weights`
  # (a closure) and `dat` does not exist. Binding both in a child environment of
  # the formula environment keeps user-supplied terms visible and makes the
  # adapter arguments resolvable.
  .model_env <- new.env(parent = environment(formula) %||% parent.frame())
  assign("dat", dat, envir = .model_env)
  assign("weights", weights, envir = .model_env)
  environment(formula) <- .model_env

  formula_used <- formula
  engine <- NULL
  extra <- list()

  if (method %in% c("theil_sen", "siegel")) {
    if (length(unique(dat[[primary]])) < 2L) .agri_stop("Median slope needs at least two distinct predictor values.")
    .require_pkg("mblm", "Theil-Sen/Siegel median regression")
    engine <- mblm::mblm(formula, dataframe = dat, repeated = identical(method, "siegel"))
  } else if (method == "quantile") {
    .require_pkg("quantreg", "quantile regression")
    formula_used <- .np_append_terms(formula, block_nm %||% character())
    engine <- quantreg::rq(formula_used, data = dat, tau = tau, weights = weights, ...)
  } else if (method == "loess") {
    engine <- stats::loess(formula, data = dat, span = span, degree = degree, weights = weights, ...)
  } else if (method == "smoothing_spline") {
    x <- dat[[primary]]; y <- dat[[response]]
    ok <- is.finite(x) & is.finite(y)
    w <- if (is.null(weights)) rep(1, sum(ok)) else weights[ok]
    engine <- stats::smooth.spline(x[ok], y[ok], w = w, ...)
  } else if (method == "kernel") {
    .require_pkg("np", "mixed-data kernel regression")
    formula_used <- .np_append_terms(formula, block_nm %||% character())
    bw <- np::npregbw(formula = formula_used, data = dat, regtype = kernel_regtype, bwmethod = bwmethod, ...)
    engine <- np::npreg(bws = bw)
    extra$bandwidth <- bw
  } else if (method == "discrete_kernel") {
    .require_pkg("np", "ordered-discrete kernel regression")
    model_dat <- dat
    model_dat[[primary]] <- ordered(as.character(as.integer(round(model_dat[[primary]]))),
                                    levels = as.character(integer_info$values))
    formula_used <- .np_append_terms(formula, block_nm %||% character())
    # Local-linear kernel regression requires at least one continuous
    # regressor. An ordered-integer support with no continuous covariate must
    # fall back to the local-constant estimator instead of failing.
    assign("model_dat", model_dat, envir = .model_env)
    dk_vars <- intersect(all.vars(formula_used[[3L]]), names(model_dat))
    dk_regtype <- kernel_regtype
    if (identical(dk_regtype, "ll") &&
        !any(vapply(model_dat[dk_vars], function(z) is.numeric(z) && !is.ordered(z), logical(1)))) {
      dk_regtype <- "lc"
    }
    bw <- np::npregbw(formula = formula_used, data = model_dat,
                      regtype = dk_regtype, bwmethod = bwmethod,
                      okertype = integer_kernel, ...)
    engine <- np::npreg(bws = bw)
    extra$bandwidth <- bw
    extra$model_data <- model_dat
  } else if (method == "unimodal_isotonic") {
    .require_pkg("Iso", "unimodal isotonic regression")
    agg <- .aggregate_integer_response(dat, primary, response, weights = weights)
    engine <- Iso::ufit(y = agg$y, x = agg$x, w = agg$w, type = "raw", ...)
    extra$unimodal_mode <- engine$mode
    extra$aggregated_integer_data <- agg
  } else if (method == "umbrella") {
    .require_pkg("cgam", "umbrella-order constrained regression")
    # The cgam umbrella cone construction is translation-sensitive: with an
    # all-positive (or all-negative) predictor its mode search degenerates
    # into a nearly constant fit, even on data with a clear peak. Centering
    # the predictor so that its range straddles zero is invisible to the
    # fitted response, because the shape term carries its own intercept, and
    # it restores the increase-then-decrease shape. The shift is stored and
    # re-applied to every prediction grid.
    formula_used <- .np_umbrella_formula(formula, primary = primary, block = block_nm)
    umb_center <- mean(range(dat[[primary]], na.rm = TRUE))
    model_dat <- dat
    model_dat[[primary]] <- model_dat[[primary]] - umb_center
    extra$umbrella_center <- umb_center
    cgam_env <- new.env(parent = asNamespace("cgam"))
    assign("dat", model_dat, envir = cgam_env)
    assign("weights", weights, envir = cgam_env)
    environment(formula_used) <- cgam_env
    engine <- cgam::cgam(formula_used, data = model_dat, family = fam, weights = weights, ...)
  } else if (method == "integer_grid") {
    base <- agri_np_regression(
      formula, data = dat, method = integer_base_method, tau = tau, family = fam,
      shape = shape, block = block_nm, block_effect = block_effect, weights = weights, na_action = "fail",
      span = span, degree = degree, k = k, gam_structure = gam_structure,
      kernel_regtype = kernel_regtype, bwmethod = bwmethod, predictor_support = "continuous",
      ...
    )
    engine <- base$engine
    formula_used <- base$formula_used
    extra$base_fit <- base
    extra$base_method <- integer_base_method
  } else if (method == "gam") {
    .require_pkg("mgcv", "generalized additive regression")
    formula_used <- .np_auto_gam_formula(formula, dat, k = k, structure = gam_structure,
                                         block = c(.np_block_term(block_nm, block_effect),
                                                   .np_spatial_terms(spatial, coord_nm, dat, k)))
    engine <- mgcv::gam(formula_used, data = dat, family = fam, weights = weights, method = "REML", ...)
  } else if (method == "smooth_quantile") {
    # A smooth of a conditional quantile, not of the mean. The agronomic point
    # is that a fertilizer can lift the good plots without lifting the poor
    # ones; the median answers "the typical plot", a low quantile answers "the
    # plot a grower is exposed to in a bad year". The fit is calibrated by the
    # pinball loss, so nothing is assumed about the shape of the response
    # distribution, only about the smoothness of the curve.
    .require_pkg("qgam", "smooth quantile regression")
    if (!is.numeric(tau) || length(tau) != 1L)
      .agri_stop("`method = \"smooth_quantile\"` fits one quantile at a time. ",
                 "Give a single `tau`, or use `agri_np_quantile_curves()` for ",
                 "a set of quantiles.")
    if (!is.finite(tau) || tau <= 0 || tau >= 1)
      .agri_stop("`tau` must lie strictly between 0 and 1.")
    formula_used <- .np_auto_gam_formula(formula, dat, k = k, structure = gam_structure,
                                         block = c(.np_block_term(block_nm, block_effect),
                                                   .np_spatial_terms(spatial, coord_nm, dat, k)))
    # qgam prints a dot per loss evaluation while it calibrates the learning
    # rate. That is progress reporting, not a message the reader needs, and it
    # would flood a vignette or an example.
    engine <- utils::capture.output(
      eng_q <- qgam::qgam(formula_used, data = dat, qu = tau,
                          argGam = list(weights = weights),
                          control = list(progress = FALSE), ...))
    engine <- eng_q
  } else if (method == "scam") {
    .require_pkg("scam", "shape-constrained additive regression")
    if (is.null(primary)) .agri_stop("SCAM requires at least one numeric predictor to constrain.")
    formula_used <- .np_scam_formula(formula, dat, primary = primary, shape = shape, k = k,
                                     block = c(.np_block_term(block_nm, block_effect),
                                               .np_spatial_terms(spatial, coord_nm, dat, k)))
    engine <- scam::scam(formula_used, data = dat, family = fam, weights = weights, ...)
  } else if (method == "cobs") {
    .require_pkg("cobs", "constrained quantile B-spline regression")
    if (length(tau) != 1L) .agri_stop("COBS requires a single `tau` value.")
    x <- dat[[primary]]; y <- dat[[response]]; ok <- is.finite(x) & is.finite(y)
    w <- if (is.null(weights)) rep(1, sum(ok)) else weights[ok]
    engine <- cobs::cobs(x[ok], y[ok], w = w, tau = tau, degree = max(1L, min(as.integer(degree), 2L)),
                         constraint = .np_cobs_constraint(shape), lambda = -1, print.mesg = FALSE, ...)
  } else if (method == "isotonic") {
    if (!shape %in% c("none", "increasing", "decreasing")) .agri_stop("Isotonic regression supports increasing or decreasing constraints only.")
    x <- dat[[primary]]; y <- dat[[response]]; ok <- is.finite(x) & is.finite(y)
    ord <- order(x[ok]); xx <- x[ok][ord]; yy <- y[ok][ord]
    sgn <- if (identical(shape, "decreasing")) -1 else 1
    engine <- .agri_isotonic_ties(xx, sgn * yy)
    extra$isotonic_sign <- sgn
  } else .agri_stop("Unknown regression method `", method, "`.")

  out <- c(list(
    call = match.call(), formula = formula, formula_used = formula_used,
    data = dat, response = response, predictors = predictors,
    numeric_predictors = numeric_predictors, factor_predictors = factor_predictors,
    primary_predictor = primary,
    block = block_nm, block_effect = block_effect,
    spatial = spatial, coords = if (identical(spatial, "none")) NULL else coord_nm,
    design = design_object, method = method, tau = tau, family = fam, shape = shape,
    engine = engine, weights = weights,
    integer_predictor = if (!is.null(integer_info)) primary else NULL,
    predictor_support = if (!is.null(integer_info)) integer_info$mode else "continuous",
    integer_support = if (!is.null(integer_info)) integer_info$values else NULL,
    integer_observed = if (!is.null(integer_info)) integer_info$observed else NULL,
    n_original = n_original, n_omitted = n_omitted, na_action = na_action,
    settings = list(span = span, degree = degree, k = k, gam_structure = gam_structure,
                    block_effect = block_effect,
                    spatial = spatial,
                    coords = if (identical(spatial, "none")) NULL else coord_nm,
                    kernel_regtype = kernel_regtype, bwmethod = bwmethod, na_action = na_action,
                    predictor_support = if (!is.null(integer_info)) integer_info$mode else "continuous",
                    integer_range = integer_range, integer_values = integer_values,
                    integer_kernel = integer_kernel, integer_base_method = integer_base_method,
                    integer_predictor = if (!is.null(integer_info)) primary else NULL,
                    backend_args = list(...))
  ), extra)
  if (is.null(out$isotonic_sign)) out$isotonic_sign <- 1
  .agri_boot_check_refit(out)
  class(out) <- "agri_np_reg_fit"
  pred <- .np_engine_predict(out, dat)
  if(length(pred)!=nrow(dat)||any(!is.finite(pred))) .agri_stop("Non-finite or misaligned fitted values; inspect engine and support.")
  if (is.matrix(pred)) pred <- pred[, 1L]
  out$fitted <- as.numeric(pred)
  out$residuals <- dat[[response]] - out$fitted
  out$metrics <- .np_metrics(dat[[response]], out$fitted)
  out
}

#' @export
print.agri_np_reg_fit <- function(x, ...) {
  cat("agriRank nonparametric regression\n")
  cat("  Method: ", x$method, "\n", sep = "")
  cat("  Response: ", x$response, "\n", sep = "")
  cat("  Predictors: ", paste(x$predictors, collapse = ", "), "\n", sep = "")
  if (length(x$factor_predictors)) {
    cat("  Qualitative predictors: ", paste(x$factor_predictors, collapse = ", "), "\n", sep = "")
    ref <- vapply(x$factor_predictors, function(f) {
      lv <- levels(x$data[[f]])
      sprintf("reference level of %s is \"%s\"", f, lv[1L])
    }, character(1))
    cat("  Note: ", paste(ref, collapse = "; "), ". Coefficients are contrasts against the reference.\n", sep = "")
  }
  if (length(x$block)) cat("  Block adjustment: ", x$block, "\n", sep = "")
  if (!identical(x$shape, "none")) cat("  Shape constraint: ", x$shape, "\n", sep = "")
  if (!is.null(x$integer_support) && length(x$integer_support)) {
    cat("  Integer decision support: {", paste(x$integer_support, collapse = ", "), "}\n", sep = "")
    if (identical(x$method, "integer_grid")) cat("  Latent base method: ", x$base_method, "\n", sep = "")
  }
  invisible(x)
}

#' @export
summary.agri_np_reg_fit <- function(object, ...) {
  ans <- list(
    method = object$method,
    formula = object$formula_used,
    metrics = object$metrics,
    backend = tryCatch(summary(object$engine), error = function(e) object$engine)
  )
  class(ans) <- "summary.agri_np_reg_fit"
  ans
}

#' @export
print.summary.agri_np_reg_fit <- function(x, ...) {
  cat("agriRank nonparametric regression summary\n")
  cat("Method: ", x$method, "\n\n", sep = "")
  print(x$metrics, row.names = FALSE)
  cat("\nBackend summary:\n")
  print(x$backend)
  invisible(x)
}

#' Predict from a nonparametric regression fit
#' @param object agri_np_reg_fit.
#' @param newdata New data frame. Defaults to training data.
#' @param interval One of `"none"`, `"confidence"` or `"prediction"`.
#'
#'   A **confidence** interval covers the mean response at a covariate setting.
#'   Analytic ones are returned only for engines that expose defensible
#'   model-based uncertainty; otherwise use [agri_np_bootstrap()].
#'
#'   A **prediction** interval covers the next individual plot, which is what a
#'   recommendation actually needs, and is always wider. It is produced by split
#'   conformal prediction through [agri_np_conformal()], so it carries a
#'   finite-sample marginal coverage guarantee rather than a distributional
#'   assumption, and it requires `scope`.
#' @param level Confidence level.
#' @param scope Required when `interval = "prediction"` and the fit declares a
#'   block. `"within_block"` covers a new plot in a block already observed;
#'   `"new_block"` covers a plot in a block not seen before, and is wider. The
#'   two answer different questions and the choice is not a default worth
#'   guessing on the user's behalf.
#' @param extrapolation One of `"warn"`, `"error"` or `"allow"`. A smoother says
#'   nothing about the response outside the range of the data it saw: beyond the
#'   support the returned value is an artefact of the chosen basis, not an
#'   estimate. With `"warn"` the prediction is returned with a warning and an
#'   `extrapolated` column; with `"error"` a request that leaves the observed
#'   envelope by more than `extrapolation_tol` of its width is refused.
#' @param extrapolation_tol Fraction of the observed range of a numeric
#'   predictor that a request may fall outside before `"error"` refuses it.
#'   Defaults to 0.1.
#' @param ... Passed to [agri_np_conformal()] when `interval = "prediction"`.
#' @export
agri_np_predict <- function(object, newdata = NULL,
                            interval = c("none", "confidence", "prediction"),
                            level = 0.95, scope = NULL,
                            extrapolation = c("warn", "error", "allow"),
                            extrapolation_tol = 0.1, ...) {
  if (!inherits(object, "agri_np_reg_fit")) .agri_stop("`object` must be an agri_np_reg_fit.")
  interval <- match.arg(interval)
  extrapolation <- match.arg(extrapolation)
  supplied <- !is.null(newdata)
  newdata <- newdata %||% object$data
  newdata <- .integer_validate_newdata(object, newdata)
  # A fit that adjusts for a block carries the block in its model formula, so
  # prediction data must say which block the prediction refers to. Failing here
  # with the variable name is clearer than letting the backend report an
  # unresolved symbol.
  if (supplied) {
    need <- unique(c(object$predictors, object$block %||% character(),
                     object$coords %||% character()))
    miss <- setdiff(need, names(as.data.frame(newdata)))
    if (length(miss))
      .agri_stop("`newdata` is missing the variable(s) used by the fitted model: ",
                 paste(miss, collapse = ", "),
                 ". Supply a value for each, for example the block level at which the prediction is intended.")
  }
  if (isTRUE(.agri_np_internal$quiet_support)) extrapolation <- "allow"
  ex <- .np_extrapolation_flag(object, newdata)
  if (!identical(extrapolation, "allow") && any(ex$flag)) {
    msg <- paste0(
      "`newdata` leaves the range of the data the smoother was fitted to: ",
      paste(sprintf("%s outside [%s, %s]", ex$detail$predictor,
                    format(ex$detail$lower, digits = 4),
                    format(ex$detail$upper, digits = 4)), collapse = "; "),
      ". A nonparametric fit carries no information beyond its support, so a ",
      "value returned there describes the basis rather than the experiment.")
    if (identical(extrapolation, "error") && any(ex$detail$excess > extrapolation_tol))
      .agri_stop(msg, " The request exceeds `extrapolation_tol` = ",
                 format(extrapolation_tol),
                 ". Use `extrapolation = \"warn\"` to obtain it anyway, and do ",
                 "not report it as an estimate.")
    .agri_warn(msg)
  }

  if (identical(interval, "prediction")) {
    out <- .np_predict_conformal(object, newdata, level = level, scope = scope, ...)
    if (any(ex$flag)) out$extrapolated <- ex$flag
    return(out)
  }

  want_se <- identical(interval, "confidence")
  supported <- object$method %in% c("gam", "scam", "cobs", "umbrella", "smooth_quantile") ||
    (identical(object$method, "integer_grid") && object$base_method %in% c("gam", "scam", "cobs"))
  if (want_se && !supported) {
    .agri_warn("Analytic confidence intervals are not standardized for this engine. Returning fitted values only; use agri_np_bootstrap() for resampling-based intervals.")
    want_se <- FALSE
  }
  out <- .np_engine_predict(object, newdata, se.fit = want_se, level = level)
  # Engines return either a data frame or a bare numeric vector, so the flag is
  # attached in whichever way the return admits. Losing it on the vector path
  # would mean the warning fires and the evidence for it disappears.
  if (any(ex$flag)) {
    if (is.data.frame(out)) out$extrapolated <- ex$flag
    else attr(out, "extrapolated") <- ex$flag
  }
  out
}

# The support guard is meant for the person asking a question, not for the
# package asking itself. Cross-validation predicts held-out rows from a fit
# trained on the remaining folds, and a bootstrap replicate predicts a fixed
# grid from a resample that may omit an extreme: both leave the training range
# by construction and legitimately so, and warning there would emit the notice
# once per fold or once per replicate.
#
# Detecting this by walking the call stack was tried and rejected. It broke
# under `tryCatch()` and `withCallingHandlers()`, which is exactly how users
# wrap calls in scripts and how testthat wraps them in tests, so the guard fell
# silent in the situations where it most needed to fire. An explicit flag set by
# the internal loops is duller and correct.
.agri_np_internal <- new.env(parent = emptyenv())
.agri_np_internal$quiet_support <- FALSE

.np_quiet_support <- function(expr) {
  old <- .agri_np_internal$quiet_support
  .agri_np_internal$quiet_support <- TRUE
  on.exit(.agri_np_internal$quiet_support <- old, add = TRUE)
  expr
}

# Which rows of newdata leave the observed envelope, and by how much relative to
# the observed width. Only numeric predictors are checked by distance; a factor
# level that was never observed is a harder failure and the backends already
# refuse it.
.np_extrapolation_flag <- function(object, newdata) {
  nd <- as.data.frame(newdata)
  flag <- rep(FALSE, nrow(nd))
  det <- list()
  for (v in object$predictors) {
    if (!v %in% names(nd)) next
    tr <- object$data[[v]]
    if (!is.numeric(tr) || !is.numeric(nd[[v]])) next
    rg <- range(tr, na.rm = TRUE)
    w <- diff(rg)
    if (!is.finite(w) || w <= 0) next
    below <- (rg[1L] - nd[[v]]) / w
    above <- (nd[[v]] - rg[2L]) / w
    out <- pmax(below, above, 0, na.rm = TRUE)
    if (any(out > 0, na.rm = TRUE)) {
      flag <- flag | (out > 0 & !is.na(out))
      det[[length(det) + 1L]] <- data.frame(
        predictor = v, lower = rg[1L], upper = rg[2L],
        excess = max(out, na.rm = TRUE),
        rows = sum(out > 0, na.rm = TRUE),
        row.names = NULL, stringsAsFactors = FALSE)
    }
  }
  list(flag = flag,
       detail = if (length(det)) do.call(rbind, det) else
         data.frame(predictor = character(), lower = numeric(),
                    upper = numeric(), excess = numeric(), rows = integer()))
}

# Prediction intervals come from split conformal prediction, which is already
# implemented and block-aware. Routing them through predict() means the user
# does not have to know that conformal prediction exists in order to obtain the
# quantity a recommendation needs.
.np_predict_conformal <- function(object, newdata, level, scope, ...) {
  if (is.null(scope)) {
    if (length(object$block)) {
      .agri_stop(
        "`interval = \"prediction\"` needs `scope`, because this fit declares ",
        "the block `", object$block[1L], "`. Use scope = \"within_block\" for a ",
        "new plot inside a block already observed, or scope = \"new_block\" for ",
        "a plot in a block not seen before. The second is wider, and using the ",
        "first where the second was meant understates the interval.")
    }
    scope <- "within_block"
  }
  scope <- match.arg(scope, c("within_block", "new_block"))
  # agri_np_conformal() returns a data frame carrying its own class and the
  # attributes that document the split, the calibration size and the achieved
  # quantile. Those are exactly what a reader needs in order to judge the
  # interval, so the object is returned intact rather than reduced to columns.
  cf <- agri_np_conformal(object, newdata = newdata, level = level,
                          scope = scope, ...)
  if (!is.data.frame(cf))
    .agri_stop("The conformal backend did not return a prediction table.")
  attr(cf, "interval") <- "prediction"
  cf
}

#' @export
predict.agri_np_reg_fit <- function(object, newdata = NULL, ...) agri_np_predict(object, newdata = newdata, ...)

#' Refit a nonparametric regression changing only what is named
#'
#' @description
#' Refits the model with the arguments given in `...` replacing the ones used
#' originally, leaving everything else as it was. Comparing two engines or
#' trying a shape constraint otherwise means retyping the whole call, which is
#' where a predictor or a block quietly goes missing between the two versions
#' being compared.
#'
#' The refit uses the data stored in the fit, that is, the data after the
#' declared `na_action` was applied. This is deliberate: it guarantees that the
#' two models are fitted to the same rows, which is the point of comparing them.
#' If the original data frame has since changed, refit from it explicitly rather
#' than through this method.
#' @param object An `agri_np_reg_fit`.
#' @param formula Optional replacement formula.
#' @param ... Arguments of [agri_np_regression()] to change, for example
#'   `method`, `shape`, `k`, `span`, `block_effect` or `gam_structure`.
#' @return A new `agri_np_reg_fit`.
#' @export
update.agri_np_reg_fit <- function(object, formula = NULL, ...) {
  if (!inherits(object, "agri_np_reg_fit")) .agri_stop("`object` must be an agri_np_reg_fit.")
  s <- object$settings %||% list()
  args <- list(
    formula = formula %||% object$formula,
    data = object$data,
    weights = object$weights,
    method = object$method,
    tau = object$tau,
    family = object$family,
    shape = object$shape,
    block = object$block %||% NULL,
    block_effect = object$block_effect %||% s$block_effect %||% "fixed",
    spatial = object$spatial %||% s$spatial %||% "none",
    coords = object$coords %||% s$coords,
    na_action = "fail",
    span = s$span, degree = s$degree, k = s$k,
    gam_structure = s$gam_structure %||% "additive",
    kernel_regtype = s$kernel_regtype %||% "ll",
    bwmethod = s$bwmethod,
    predictor_support = s$predictor_support %||% "continuous",
    integer_predictor = s$integer_predictor,
    integer_range = s$integer_range,
    integer_values = s$integer_values,
    integer_kernel = s$integer_kernel %||% "wangvanryzin",
    integer_base_method = s$integer_base_method %||% "gam")
  new <- list(...)
  bad <- setdiff(names(new), names(formals(agri_np_regression)))
  if (length(bad))
    .agri_stop("Not an argument of agri_np_regression(): ",
               paste(bad, collapse = ", "), ".")
  if ("data" %in% names(new) && !is.null(object$weights) && !"weights" %in% names(new))
    .agri_stop("Supply explicit weights when replacing data in a weighted fit.")
  dots <- s$backend_args %||% list()
  if (length(dots)) {
    invisible(.np_refit_args(object, object$data, seq_len(nrow(object$data)),
                             override = if ("method" %in% names(new)) list(method = new$method) else list()))
  }
  args[names(new)] <- new
  args <- args[!vapply(args, is.null, logical(1))]
  do.call(agri_np_regression, c(args, dots))
}

# Effective degrees of freedom, when the engine exposes them. Reported next to
# any R-squared so that a high value obtained through flexibility is visible.
.np_effective_df <- function(object) {
  z <- switch(object$method,
    smoothing_spline = object$engine$df,
    loess = object$engine$enp,
    gam = ,
    scam = tryCatch(sum(summary(object$engine)$edf), error = function(e) NULL),
    theil_sen = ,
    siegel = ,
    quantile = tryCatch(length(stats::coef(object$engine)), error = function(e) NULL),
    isotonic = tryCatch(length(unique(object$engine$yf)), error = function(e) NULL),
    unimodal_isotonic = tryCatch(length(unique(object$engine$y)), error = function(e) NULL),
    integer_grid = tryCatch(.np_effective_df(object$base_fit), error = function(e) NULL),
    NULL)
  if (is.null(z) || !length(z)) NA_real_ else as.numeric(z[1L])
}

# Out-of-fold coefficient of determination. Unlike the fitted pseudo-R2, this
# one does not improve by making the smoother more flexible.
.np_cv_r2 <- function(object, kfold = 5L, seed = 1, cv_scope = "within_block") {
  d <- object$data
  n <- nrow(d)
  kfold <- .agri_cv_k(kfold,n)
  y <- d[[object$response]]
  pred <- rep(NA_real_, n)
  # Same fold rule as agri_np_compare(). Before 0.14.0 this function assigned
  # rows at random even when a block was declared, so the two cross-validation
  # routines of the package answered the same question differently.
  folds <- .np_cv_folds(d, object$block %||% character(), kfold, seed, cv_scope)
  kfold <- length(unique(folds))
  # See agri_np_compare(): a held-out block has no estimable effect, so under
  # new_block the term is dropped and the error refers to an average block.
  if (identical(cv_scope,"new_block") && any(object$block %in% all.vars(object$formula[[3L]])))
    .agri_stop("For new_block validation, remove the explicit block from the scientific formula and declare it via block.")
  fold_block <- if (identical(cv_scope, "new_block")) NULL else object$block
  .np_quiet_support({
    for (k in seq_len(kfold)) {
      tr <- d[folds != k, , drop = FALSE]
      te <- d[folds == k, , drop = FALSE]
      fitk <- tryCatch(.np_refit_rows(object, tr, which(folds != k),
                                      override = list(block = fold_block)), error = function(e) NULL)
      if (is.null(fitk)) next
      pp <- tryCatch(agri_np_predict(fitk, te), error = function(e) NULL)
      if (is.null(pp)) next
      if (is.matrix(pp)) pp <- pp[, 1L]
      if (is.data.frame(pp)) pp <- pp[[intersect(c("fit", "fitted"), names(pp))[1L]]]
      if (is.numeric(pp) && length(pp)==nrow(te)) pred[folds == k] <- as.numeric(pp)
    }
  })
  ok <- is.finite(pred) & is.finite(y)
  if (!all(ok) || sum(ok) < 3L) return(NA_real_)
  sst <- sum((y[ok] - mean(y[ok]))^2)
  if (!(sst > 0)) return(NA_real_)
  1 - sum((y[ok] - pred[ok])^2) / sst
}

#' Regression diagnostics and predictive-error summaries
#' @param cv_scope With a declared block, which question `cv_r2` answers.
#'   `"within_block"` stratifies the folds and reports the error of predicting
#'   another plot in a block already observed; `"new_block"` holds out whole
#'   blocks and reports the error of predicting a block never seen. Identical in
#'   meaning and in wording to the argument of [agri_np_compare()], so that the
#'   two cross-validation routines of the package answer the same question.
#' @export
agri_np_diagnostics <- function(object, cv = FALSE, kfold = 5L, seed = 1,
                                cv_scope = c("within_block", "new_block")) {
  if (!inherits(object, "agri_np_reg_fit")) .agri_stop("`object` must be an agri_np_reg_fit.")
  cv_scope <- match.arg(cv_scope)
  res <- object$residuals
  fit <- object$fitted
  ok <- is.finite(res) & is.finite(fit)
  spearman_rf <- if (sum(ok) >= 4L) suppressWarnings(stats::cor(res[ok], fit[ok], method = "spearman")) else NA_real_
  details <- list()
  if (object$method == "smoothing_spline") details <- list(df = object$engine$df, spar = object$engine$spar)
  if (object$method == "loess") details <- list(enp = object$engine$enp, trace_hat = object$engine$trace.hat)
  if (object$method %in% c("kernel", "discrete_kernel")) details <- list(bandwidth = object$bandwidth)
  if (object$method == "unimodal_isotonic") details <- list(mode = object$unimodal_mode, mse = object$engine$mse)
  if (object$method == "integer_grid") details <- list(base_method = object$base_method, integer_support = object$integer_support)
  if (object$method %in% c("gam", "scam")) {
    sm <- tryCatch(summary(object$engine), error = function(e) NULL)
    if (!is.null(sm)) details$edf <- tryCatch(sum(sm$edf), error = function(e) NA_real_)
  }
  # Explained-variation indices. Three are reported because they answer
  # different questions and can disagree, which is itself informative.
  y <- object$data[[object$response]]
  oky <- is.finite(y) & is.finite(fit)
  sst <- sum((y[oky] - mean(y[oky]))^2)
  sse <- sum((y[oky] - fit[oky])^2)
  pseudo_r2 <- if (sst > 0) 1 - sse / sst else NA_real_
  spearman_r2 <- if (sum(oky) >= 4L)
    suppressWarnings(stats::cor(y[oky], fit[oky], method = "spearman"))^2 else NA_real_
  edf <- .np_effective_df(object)
  cv_r2 <- NA_real_
  if (isTRUE(cv)) cv_r2 <- .np_cv_r2(object, kfold = kfold, seed = seed,
                                     cv_scope = cv_scope)

  r2 <- data.frame(
    pseudo_r2 = pseudo_r2,
    cv_r2 = cv_r2,
    spearman_r2 = spearman_r2,
    effective_df = edf,
    n = sum(oky)
  )
  attr(r2, "cv_scope") <- if (isTRUE(cv) && length(object$block)) cv_scope else NA_character_
  attr(r2, "note") <- paste0(
    "pseudo_r2 = 1 - SSE/SST on the fitted values; it rewards flexibility and must be read next to effective_df. cv_r2 uses out-of-fold predictions and is the honest one for comparing engines. spearman_r2 is the squared rank correlation between observed and fitted, coherent with the rank-based estimands of the package. None of them is the least-squares R-squared of a linear model.",
    if (isTRUE(cv) && length(object$block))
      paste0(" cv_r2 was computed with cv_scope = \"", cv_scope, "\"", 
             if (identical(cv_scope, "within_block"))
               "; it therefore refers to another plot in a block already observed, which is the more flattering of the two questions." else
               "; whole blocks were held out.")
    else "")

  list(
    method = object$method,
    metrics = object$metrics,
    r2 = r2,
    residual_median = stats::median(res, na.rm = TRUE),
    residual_MAD = stats::mad(res, na.rm = TRUE),
    residual_fitted_spearman = spearman_rf,
    n_missing_response = sum(is.na(object$data[[object$response]])),
    n_original = object$n_original %||% nrow(object$data),
    n_omitted = object$n_omitted %||% 0L,
    na_action = object$na_action %||% "fail",
    details = details
  )
}

# Fold assignment, shared by agri_np_compare() and .np_cv_r2() so that the two
# cross-validation routines of the package cannot drift apart. Before 0.14.0
# they did: agri_np_compare() stratified within blocks while .np_cv_r2()
# assigned rows at random, so the same model reported two different validated
# errors depending on which function was asked.
#
# The two scopes answer different questions, and neither is wrong:
#
#   within_block  folds are stratified, every block appears in training. This
#                 estimates the error of predicting another plot in a block
#                 already observed. It is the optimistic answer, because plot
#                 mates sit on both sides of the split.
#   new_block     folds are grouped, whole blocks are held out. This estimates
#                 the error of predicting a plot in a block never seen, which
#                 is the question a recommendation actually poses.
#
# This is the same distinction that agri_np_conformal() exposes through its own
# `scope`, and the wording is deliberately identical.
.np_cv_folds <- function(data, block_nm, kfold, seed, scope = "within_block") {
  n <- nrow(data)
  kfold <- .agri_cv_k(kfold,n)
  scope <- match.arg(scope,c("within_block","new_block"))
  if (!length(block_nm)) {
    if (identical(scope, "new_block"))
      .agri_stop("`cv_scope = \"new_block\"` needs a declared block; without one ",
                 "there are no groups to hold out.")
    return(.seed_eval(seed, sample(rep(seq_len(kfold), length.out = n))))
  }
  .check_vars(block_nm,data)
  b <- as.character(data[[block_nm]])
  if(anyNA(b)||any(!nzchar(b))) .agri_stop("Missing block identifiers in cross-validation.")
  if (identical(scope, "new_block")) {
    lv <- unique(b)
    if (length(lv) < 2L)
      .agri_stop("Holding out whole blocks needs at least two blocks; this ",
                 "design has ", length(lv), ".")
    k <- min(kfold, length(lv))
    assign_lv <- .seed_eval(seed, sample(rep(seq_len(k), length.out = length(lv))))
    return(assign_lv[match(b, lv)])
  }
  if(any(table(b)<2L)) .agri_stop("Within-block validation needs at least two observations in every block.")
  folds <- integer(n)
  .seed_eval(seed, {
    for (lv in unique(b)) {
      ii <- which(b == lv)
      labels <- rep(sample.int(kfold),length.out=length(ii))
      folds[ii] <- labels[sample.int(length(ii))]
    }
    # Reindex used folds. No block may be entirely assigned to one fold.
    match(folds,sort(unique(folds)))
  })
}

#' Compare regression engines by cross-validation
#'
#' @description
#' Compares predictive performance without using the comparison to choose the
#' smallest inferential p-value.
#' @param cv_scope With a declared block, which question the validated error
#'   answers. `"within_block"` stratifies the folds, so every block appears in
#'   training and the estimate refers to another plot in a block already
#'   observed. `"new_block"` holds out whole blocks, which is the error of
#'   predicting where nothing was measured, and is the relevant one for a
#'   recommendation. The two differ, often substantially, and the first is
#'   always the more flattering.
#'
#'   Under `"new_block"` the block term is dropped from the fold models. A block
#'   that was held out has no estimated effect, so a model carrying it could
#'   return only `NA` for every held-out row. Dropping it makes the validated
#'   error refer to a block of average fertility, which is the only thing an
#'   unobserved block can mean.
#' @export
agri_np_compare <- function(formula, data,
                            methods = c("smoothing_spline", "loess", "kernel", "gam"),
                            block = NULL, kfold = 5L, seed = 1,
                            metric = c("RMSE", "MAE", "MedAE"),
                            cv_scope = c("within_block", "new_block"), ...) {
  metric <- match.arg(metric)
  cv_scope <- match.arg(cv_scope)
  if (!inherits(formula,"formula")) .agri_stop("Supply an explicit regression formula.")
  data <- as.data.frame(data)
  bexpr <- substitute(block)
  evaluated <- TRUE
  bval <- tryCatch(block,error=function(e) {evaluated <<- FALSE; NULL})
  block_nm <- if (evaluated && is.null(bval)) character() else if (is.character(bval)) bval else .capture_names(bexpr, names(data))
  if (length(block_nm) > 1L) .agri_stop("Cross-validation currently accepts at most one agronomic block variable.")
  .check_vars(c(block_nm,all.vars(formula)), data)
  n <- nrow(data)
  if (n < 6L) .agri_stop("Cross-validation requires at least six observations.")
  y <- data[[.response_names(formula)[1L]]]
  if(!is.numeric(y)||!is.null(dim(y))||any(!is.finite(y))) .agri_stop("Cross-validation requires complete finite observed responses.")
  if(!is.character(methods)||!length(methods)||anyNA(methods)||anyDuplicated(methods)) .agri_stop("Supply distinct candidate method names.")
  kfold <- .agri_cv_k(kfold,n)
  folds <- .np_cv_folds(data, block_nm, kfold, seed, cv_scope)
  kfold <- length(unique(folds))
  if(identical(cv_scope,"new_block")&&any(block_nm %in% all.vars(formula[[3L]])))
    .agri_stop("For new_block validation, remove explicit block terms from the scientific formula and declare block via block.")
  fold_block <- if (identical(cv_scope,"new_block")) NULL else block_nm
  dots <- list(...)
  if(length(dots)&&(is.null(names(dots))||anyNA(names(dots))||any(!nzchar(names(dots)))||anyDuplicated(names(dots)))) .agri_stop("Cross-validation requires uniquely named model arguments.")
  if(any(names(dots)%in%c("formula","data","method","block"))) .agri_stop("Duplicate cross-validation model arguments.")
  w <- dots$weights
  if(!is.null(w)&&(!is.numeric(w)||!is.null(dim(w))||length(w)!=n||any(!is.finite(w)|w<0)||!any(w>0))) .agri_stop("Invalid cross-validation observation weights.")
  # Use the same evaluation rows for every ranked candidate. Partial predictions
  # remain inspectable, but no score from a selected subset ranks a model.
  predictions <- matrix(NA_real_,n,length(methods),dimnames=list(NULL,methods)); ledger <- list()
  out <- .np_quiet_support(lapply(seq_along(methods),function(j) {
    m <- methods[j]; pred <- rep(NA_real_,n); failures <- 0L
    for(f in seq_len(kfold)) {
      i <- which(folds!=f); h <- which(folds==f); args <- dots
      if(!is.null(w)) args$weights <- .agri_boot_observation_weights(w,i,n)
      notes <- character(); stage <- "fit"
      result <- tryCatch(withCallingHandlers({
        z <- do.call(agri_np_regression,c(list(formula=formula,data=data[i,,drop=FALSE],method=m,block=fold_block),args))
        .agri_boot_check_refit(z); stage <- "prediction"
        pp <- agri_np_predict(z,data[h,,drop=FALSE]); if(is.matrix(pp)) pp <- pp[,1L]
        if(!is.numeric(pp)||length(pp)!=length(h)) stop("Prediction length or type mismatch.")
        list(pred=as.numeric(pp),reason=if(any(!is.finite(pp))) "Nonfinite held-out predictions" else "")
      },warning=function(w) {notes <<- c(notes,conditionMessage(w)); invokeRestart("muffleWarning")}),
      error=function(e) list(pred=rep(NA_real_,length(h)),reason=paste(stage,conditionMessage(e),sep=": ")))
      pred[h] <- result$pred; n_ok <- sum(is.finite(result$pred))
      if(n_ok!=length(h)||nzchar(result$reason)) failures <- failures+1L
      ledger[[length(ledger)+1L]] <<- data.frame(method=m,fold=f,n_train=length(i),n_test=length(h),n_pred=n_ok,
        reason=result$reason,warnings=paste(unique(notes),collapse=" | "),stringsAsFactors=FALSE)
    }
    predictions[,j] <<- pred
    met <- .np_metrics(y,pred)
    complete <- all(is.finite(pred))
    if(!complete) met[setdiff(names(met),"n")] <- NA_real_
    data.frame(method=m,met,selected_metric=met[[metric]],failures=failures,coverage=sum(is.finite(pred))/n,
      eligible=complete,stringsAsFactors=FALSE)
  }))
  ans <- do.call(rbind, out)
  ans <- ans[order(ans$selected_metric), , drop = FALSE]
  rownames(ans) <- NULL
  attr(ans,"predictions") <- data.frame(row=seq_len(n),fold=folds,observed=y,predictions,check.names=FALSE)
  attr(ans,"fold_diagnostics") <- do.call(rbind,ledger)
  attr(ans,"scoring") <- "Unweighted held-out predictive error on all rows; only complete predictions are ranked. Fitting weights are subset within each training fold."
  if(any(!ans$eligible)) .agri_warn("Some candidates have incomplete held-out predictions; their ranking metrics are unavailable. Inspect fold_diagnostics.")
  attr(ans, "metric") <- metric
  attr(ans, "cv_scope") <- if (length(block_nm)) cv_scope else "no_block"
  attr(ans, "kfold") <- kfold
  attr(ans, "note") <- paste0(
    "Cross-validation ranks predictive error only; it does not select an ",
    "inferential method by p-value.",
    if (length(block_nm) && identical(cv_scope, "within_block"))
      " Folds are stratified within blocks, so this is the error of predicting another plot in an observed block. For the error of predicting a new block, use cv_scope = \"new_block\"."
    else if (length(block_nm)) " Whole blocks are held out, so this is the error of predicting a block never observed."
    else "")
  class(ans) <- c("agri_np_compare", class(ans))
  ans
}

#' Numerical derivative of a fitted regression curve
#' @export
agri_np_derivative <- function(object, predictor = NULL, n = 200L, fixed = list(), h = NULL) {
  if (!inherits(object, "agri_np_reg_fit")) .agri_stop("`object` must be an agri_np_reg_fit.")
  if (!is.null(object$integer_support) && length(object$integer_support)) {
    .agri_warn("An instantaneous derivative is not an admissible decision quantity for an integer-support fit. Returning first finite differences instead.")
    return(agri_integer_difference(object, order = 1L, fixed = fixed))
  }
  predictor <- predictor %||% object$primary_predictor
  grid <- .np_prediction_grid(object, predictor = predictor, n = n, fixed = fixed)
  x <- grid[[predictor]]
  if (is.null(h)) h <- max(diff(range(x)), .Machine$double.eps) / 1000
  gp <- grid; gm <- grid
  xr <- range(x)
  gp[[predictor]] <- pmin(x + h, xr[2L]); gm[[predictor]] <- pmax(x - h, xr[1L])
  yp <- agri_np_predict(object, gp); ym <- agri_np_predict(object, gm)
  if (is.matrix(yp)) yp <- yp[, 1L]
  if (is.matrix(ym)) ym <- ym[, 1L]
  data.frame(predictor = predictor, x = x, derivative = (as.numeric(yp) - as.numeric(ym)) / (gp[[predictor]] - gm[[predictor]]))
}

#' Locate a smoothed agronomic optimum or minimum
#'
#' @description
#' Searches the fitted curve over the observed predictor range. This is a
#' descriptive optimum of the selected smoother, not an economic optimum and
#' not a substitute for a prespecified parametric response model when such a
#' model is scientifically required.
#' @export
agri_np_optimum <- function(object, predictor = NULL, objective = c("max", "min"),
                            n = 500L, fixed = list(), range = NULL) {
  if (!inherits(object, "agri_np_reg_fit")) .agri_stop("`object` must be an agri_np_reg_fit.")
  objective <- match.arg(objective)
  predictor <- predictor %||% object$primary_predictor
  grid <- .np_prediction_grid(object, predictor = predictor, n = n, fixed = fixed, range = range)
  p <- agri_np_predict(object, grid)
  if (is.matrix(p)) p <- p[, 1L]
  p <- as.numeric(p)
  idx <- if (objective == "max") which.max(p) else which.min(p)
  data.frame(
    predictor = predictor,
    optimum = grid[[predictor]][idx],
    fitted_response = p[idx],
    objective = objective,
    at_boundary = idx %in% c(1L, nrow(grid)),
    support = if (!is.null(object$integer_support) && length(object$integer_support)) object$predictor_support else "continuous",
    row.names = NULL
  )
}

# Return source indices on request so observation weights stay paired with rows.
.bootstrap_sample <- function(data, cluster = NULL, relabel = TRUE,
                              return_indices = FALSE) {
  if (!length(cluster)) cluster <- NULL
  plan <- .agri_boot_plan(data, if (is.null(cluster)) "cases" else "cluster", cluster = cluster)
  draw <- .agri_boot_draw(plan)
  ii <- draw$indices
  ans <- data[ii, , drop = FALSE]
  if (!is.null(cluster)) {
    cl <- as.character(data[[cluster]])
    ans[[cluster]] <- if (isTRUE(relabel)) factor(paste0(cl[ii], "__boot", draw$cluster_instance))
                     else factor(cl[ii], levels = unique(cl))
  }
  if (isTRUE(return_indices)) list(data = ans, indices = ii) else ans
}

.agri_boot_validate <- function(B, level = 0.95, min_valid = NULL) {
  if (!is.numeric(B) || length(B) != 1L || !is.finite(B) ||
      B < 2 || B != floor(B) || B > .Machine$integer.max)
    .agri_stop("`B` must be a finite integer of at least 2.")
  if (!is.numeric(level) || length(level) != 1L || !is.finite(level) ||
      level <= 0 || level >= 1)
    .agri_stop("`level` must lie strictly between 0 and 1.")
  if (!is.null(min_valid) && (!is.numeric(min_valid) || length(min_valid) != 1L ||
      !is.finite(min_valid) || min_valid <= 0 || min_valid > 1))
    .agri_stop("`min_valid` must be NULL or a proportion in (0, 1].")
  invisible(TRUE)
}

# B below 999 is a speed device for examples and vignettes. The note is raised
# once per session so teaching material stays readable while an interactive
# user still sees it at the first undersized call.
.agri_state <- new.env(parent = emptyenv())
.np_check_B <- function(B) {
  if (B < 999L && !isTRUE(getOption("agriRank.quiet_small_B")) &&
      is.null(.agri_state$small_B_warned)) {
    .agri_state$small_B_warned <- TRUE
    .agri_warn("B < 999 is a speed device for examples and vignettes; final inference needs B >= 999. Silence this note with options(agriRank.quiet_small_B = TRUE).")
  }
}

# A coefficient replicate is comparable with the original vector only when it
# estimates exactly the same parameters. Dummy coefficients of qualitative
# factors can be reordered, or lost when a bootstrap sample depletes a level,
# so alignment is by term name; anything else is a failed replicate, not data
# to be read in the original order.
.np_align_coefficients <- function(original, pp) {
  if (length(pp) != length(original)) return(NULL)
  if (is.null(names(original)) || is.null(names(pp))) return(pp)
  if (!identical(sort(names(pp)), sort(names(original)))) return(NULL)
  pp[names(original)]
}

# Names of the coefficients attributable to the agronomic block. Block effects
# are nuisance adjustment terms: under cluster resampling their meaning changes
# with every draw of the blocks, so they must not enter a coefficient
# bootstrap target.
.np_block_term_names <- function(object) {
  b <- object$block
  if (!length(b)) return(character())
  x <- object$data[[b]]
  if (!is.factor(x)) x <- factor(x)
  mm <- tryCatch(stats::model.matrix(~., data = stats::setNames(list(x), b)),
                 error = function(e) NULL)
  if (is.null(mm)) return(character())
  setdiff(colnames(mm), "(Intercept)")
}

# Resolve the cluster argument received through non-standard evaluation. A
# forwarded NULL promise must fall back to the declared block, never be read
# as a variable literally named after the forwarding formal.
.np_resolve_cluster <- function(object, cexpr, cval) {
  if (identical(cexpr, quote(NULL))) return(object$block)
  if (is.null(cval)) return(NULL)
  if (is.character(cval)) return(cval)
  .capture_names(cexpr, names(object$data))
}

#' Cluster-aware bootstrap confidence bands for a regression curve
#' @param ci_method Pointwise interval method: percentile, basic, or normal.
#' @param min_valid Optional minimum fraction of complete finite targets; NULL permits partial failures with a warning.
#' @param parallel Distribute the replicates over a `future` plan. Defaults to
#'   `FALSE`, and the default should stay `FALSE` for small problems: starting
#'   workers and shipping the data costs more than it saves below a few hundred
#'   replicates. It requires the `future.apply` package and a plan set by the
#'   user, for example `future::plan(future::multisession)`.
#'
#'   The result does not depend on it. Each replicate is drawn from its own
#'   L'Ecuyer-CMRG substream, so replicate `b` is the same object whichever
#'   worker computes it and in whatever order, and a run with four cores gives
#'   the same interval as a run with one.
#' @export
agri_np_bootstrap <- function(object, newdata = NULL, predictor = NULL,
                              B = 499L, level = 0.95, seed = 1,
                              cluster = NULL, n = 200L, fixed = list(),
                              target = c("curve", "coefficients"),
                              band = c("pointwise", "simultaneous"),
                              keep_replicates = FALSE, parallel = FALSE,
                              ci_method = c("percentile", "basic", "normal"),
                              min_valid = NULL) {
  if (!inherits(object, "agri_np_reg_fit")) .agri_stop("`object` must be an agri_np_reg_fit.")
  target <- match.arg(target)
  band <- match.arg(band)
  ci_method <- match.arg(ci_method)
  .agri_boot_validate(B, level, min_valid)
  if (band == "simultaneous" && ci_method != "percentile")
    .agri_stop("`ci_method` applies only to pointwise intervals; use the default for simultaneous bands.")
  if (isTRUE(parallel) && is.null(seed)) .agri_stop("Parallel bootstrap requires an explicit seed.")
  .np_check_B(B)
  cexpr <- substitute(cluster)
  evaluated <- TRUE
  cval <- tryCatch(cluster, error = function(e) { evaluated <<- FALSE; NULL })
  cluster_nm <- if (identical(cexpr, quote(NULL))) object$block
                else if (!evaluated) .capture_names(cexpr, names(object$data))
                else if (is.null(cval) || (length(cval) == 1L && is.na(cval))) NULL
                else if (is.character(cval)) cval
                else .capture_names(cexpr, names(object$data))
  if (length(cluster_nm) > 1L) .agri_stop("Bootstrap currently supports at most one cluster variable.")
  if (length(cluster_nm)) {
    .check_vars(cluster_nm, object$data)
    if (anyNA(object$data[[cluster_nm]])) .agri_stop("Bootstrap cluster contains missing identifiers.")
    if (length(unique(object$data[[cluster_nm]])) < 2L) .agri_stop("At least two distinct clusters are needed for cluster bootstrap.")
  }
  # Coefficients are only meaningful for the engines that define them; the
  # extractor refuses the others with an explicit message. Block adjustment
  # terms are excluded from the target: under cluster resampling their meaning
  # changes with every draw of the blocks, so only the scientific coefficients
  # of the declared formula are resampled.
  internal_grid <- FALSE
  if (identical(target, "coefficients")) {
    original_full <- stats::coef(object)
    block_terms <- .np_block_term_names(object)
    original <- if (is.null(names(original_full))) original_full
                else original_full[setdiff(names(original_full), block_terms)]
    if (!length(original))
      .agri_stop("No scientific coefficient remains after removing the block adjustment terms from the bootstrap target.")
    newdata <- NULL
  } else {
    internal_grid <- is.null(newdata)
    if (is.null(newdata)) newdata <- .np_prediction_grid(object, predictor = predictor, n = n, fixed = fixed)
    original <- agri_np_predict(object, newdata)
    if (is.matrix(original)) original <- original[, 1L]
  }
  if (!length(original) || any(!is.finite(original)))
    .agri_stop("The original bootstrap target must be finite and nonempty.")
  invisible(.np_refit_args(object, object$data, seq_len(nrow(object$data))))
  sample_plan <- .agri_boot_plan(object$data,if(length(cluster_nm)) "cluster" else "cases",
    cluster=if(length(cluster_nm)) cluster_nm else NULL)
  # One independent substream per replicate, so that replicate b is the same
  # whether the loop ran in order, out of order, or split across workers. That
  # is what makes the parallel branch below safe.
  one_replicate <- function(b) {
    notes <- character()
    stage <- "sample"
    result <- tryCatch(withCallingHandlers({
      draw <- .agri_boot_draw(sample_plan)
      db <- object$data[draw$indices,,drop=FALSE]
      if(length(cluster_nm)) {
        cl <- as.character(object$data[[cluster_nm]])
        db[[cluster_nm]] <- factor(cl[draw$indices],levels=unique(cl))
      }
      stage <- "refit"
      z <- .np_refit_rows(object, db, draw$indices)
      stage <- "convergence"
      .agri_boot_check_refit(z)
      stage <- "target"
      target_data <- newdata
      if (internal_grid && length(object$block) &&
          object$block[1L] %in% names(target_data)) {
        # A cluster draw can omit the reference block level of the internal
        # grid. Evaluate the refit at a block level it observed instead of
        # discarding an otherwise valid replicate.
        block_var <- object$block[1L]
        if (is.factor(target_data[[block_var]])) {
          observed <- levels(droplevels(z$data[[block_var]]))
          if (!length(observed)) observed <- unique(as.character(z$data[[block_var]]))
          target_data[[block_var]] <- factor(
            rep(observed[1L], nrow(target_data)),
            levels = levels(z$data[[block_var]]))
        }
      }
      pp <- if (identical(target, "coefficients")) stats::coef(z) else
        agri_np_predict(z, target_data, extrapolation = "allow")
      if (is.matrix(pp)) pp <- pp[, 1L]
      if (identical(target, "coefficients")) {
        if (length(block_terms) && !is.null(names(pp)))
          pp <- pp[setdiff(names(pp), block_terms)]
        pp <- .np_align_coefficients(original, pp)
      }
      if (is.null(pp) || length(pp) != length(original) || any(!is.finite(pp)))
        stop("Non-finite or misaligned bootstrap target.", call. = FALSE)
      list(value = as.numeric(pp), status = "valid", reason = "")
    }, warning = function(w) {
      notes <<- c(notes, conditionMessage(w))
      invokeRestart("muffleWarning")
    }), error = function(e) list(value = NULL, status = stage,
                                 reason = conditionMessage(e)))
    result$warnings <- paste(unique(notes), collapse = " | ")
    result
  }
  res <- .np_quiet_support(.agri_boot_run(B,seed,parallel,one_replicate))
  collected <- .agri_boot_collect(res, length(original), min_valid)
  ledger <- collected$ledger; valid <- collected$valid; boot <- collected$draws
  successful <- collected$successful; failures <- collected$failures
  good <- boot[, valid, drop = FALSE]
  intervals <- .agri_boot_ci(original, good, level, ci_method)
  lower <- intervals$lower; upper <- intervals$upper; se <- intervals$se
  if (identical(band, "simultaneous")) {
    joint <- .agri_fixed_max_band(original,good,level)
    lower <- joint$lower; upper <- joint$upper
  }

  out <- if (identical(target, "coefficients")) {
    data.frame(term = names(original) %||% paste0("b", seq_along(original)),
               estimate = as.numeric(original), lower = lower, upper = upper,
               stringsAsFactors = FALSE)
  } else {
    cbind(newdata, fit = as.numeric(original), lower = lower, upper = upper)
  }
  attr(out, "B") <- B
  attr(out, "failures") <- failures
  attr(out, "successful") <- successful
  attr(out, "valid_fraction") <- successful / B
  attr(out, "diagnostics") <- ledger
  attr(out, "bootstrap_summary") <- collected$summary
  attr(out, "bootstrap_bias") <- intervals$bias
  attr(out, "bootstrap_se") <- intervals$se
  attr(out, "ci_method") <- if (band == "simultaneous") "standardized_max_deviation" else ci_method
  attr(out, "seed") <- seed
  attr(out, "cluster") <- cluster_nm
  attr(out, "level") <- level
  attr(out, "target") <- target
  attr(out, "band") <- band
  attr(out, "predictor") <- if (identical(target, "curve")) (predictor %||% object$primary_predictor) else NULL
  attr(out, "response") <- object$response
  # The replicates are what make a histogram of the slope, a cloud of fitted
  # curves or a custom band possible. They are kept only on request because
  # they are B times larger than the summary.
  if (isTRUE(keep_replicates)) attr(out, "replicates") <- boot
  class(out) <- c("agri_np_bootstrap", class(out))
  out
}


.require_integer_fit <- function(object) {
  if (!inherits(object, "agri_np_reg_fit"))
    .agri_stop("`object` must be an agri_np_reg_fit.")
  if (is.null(object$integer_support) || !length(object$integer_support))
    .agri_stop("This function requires a regression fit with an explicit integer decision support.")
  invisible(TRUE)
}

#' Predict only at admissible integer values
#'
#' @description
#' Evaluates the fitted regression on its declared integer decision support.
#' Non-integer values and integers outside the support are never generated.
#' @param object An integer-support `agri_np_reg_fit`.
#' @param support Optional subset of the fitted integer support.
#' @param fixed Named values for other covariates.
#' @param interval `none` or `confidence` when supported by the backend.
#' @param level Confidence level.
#' @export
agri_integer_predict <- function(object, support = NULL, fixed = list(),
                                 interval = c("none", "confidence"), level = 0.95) {
  .require_integer_fit(object)
  interval <- match.arg(interval)
  support <- support %||% object$integer_support
  if (!is.numeric(support) || !.integerish(support))
    .agri_stop("`support` must contain integer values.")
  support <- as.integer(round(support))
  grid <- .integer_prediction_grid(object, fixed = fixed, support = support)
  pp <- agri_np_predict(object, grid, interval = interval, level = level)
  predictor <- object$integer_predictor %||% object$primary_predictor
  out <- data.frame(integer_value = grid[[predictor]], stringsAsFactors = FALSE)
  names(out)[1L] <- predictor
  if (is.data.frame(pp) && all(c("fit", "lower", "upper") %in% names(pp))) {
    out <- cbind(out, pp)
  } else {
    if (is.matrix(pp)) pp <- pp[, 1L]
    out$fit <- as.numeric(pp)
  }
  out
}

#' Finite differences on an integer decision support
#'
#' @description
#' Replaces an instantaneous derivative by changes between admissible integer
#' decisions. First differences report the fitted response change between
#' consecutive support values. Second differences are defined only when the
#' support is consecutive with unit spacing.
#' @param object An integer-support regression fit.
#' @param order Difference order, 1 or 2.
#' @param fixed Named values for other covariates.
#' @export
agri_integer_difference <- function(object, order = 1L, fixed = list()) {
  .require_integer_fit(object)
  order <- as.integer(order)
  if (!order %in% c(1L, 2L)) .agri_stop("`order` must be 1 or 2.")
  predictor <- object$integer_predictor %||% object$primary_predictor
  pr <- agri_integer_predict(object, fixed = fixed)
  x <- pr[[predictor]]
  y <- pr$fit
  if (length(x) < order + 1L) .agri_stop("The integer support is too small for the requested difference order.")
  if (order == 1L) {
    dx <- diff(x)
    return(data.frame(
      from = x[-length(x)], to = x[-1L], delta_x = dx,
      fit_from = y[-length(y)], fit_to = y[-1L],
      difference = diff(y), difference_per_integer = diff(y) / dx,
      row.names = NULL
    ))
  }
  if (any(diff(x) != 1L))
    .agri_stop("Second finite differences require consecutive unit-spaced integer support. Refit with predictor_support = 'integer_range' when interpolation to unobserved integers is scientifically acceptable.")
  data.frame(
    center = x[2:(length(x)-1L)],
    fit_left = y[1:(length(y)-2L)],
    fit_center = y[2:(length(y)-1L)],
    fit_right = y[3:length(y)],
    second_difference = y[3:length(y)] - 2*y[2:(length(y)-1L)] + y[1:(length(y)-2L)],
    row.names = NULL
  )
}

#' Locate a maximum or minimum on the admissible integer support
#'
#' @param object An integer-support regression fit.
#' @param objective `max` or `min`.
#' @param fixed Named values for other covariates.
#' @param tolerance Numerical tolerance for declaring tied optima.
#' @export
agri_integer_optimum <- function(object, objective = c("max", "min"),
                                 fixed = list(), tolerance = sqrt(.Machine$double.eps)) {
  .require_integer_fit(object)
  objective <- match.arg(objective)
  predictor <- object$integer_predictor %||% object$primary_predictor
  pr <- agri_integer_predict(object, fixed = fixed)
  y <- pr$fit
  best <- if (objective == "max") max(y, na.rm = TRUE) else min(y, na.rm = TRUE)
  idx <- which(abs(y - best) <= tolerance * max(1, abs(best)))
  ans <- list(
    predictor = predictor,
    objective = objective,
    optima = data.frame(integer_value = pr[[predictor]][idx], fitted_response = y[idx]),
    best_response = best,
    at_boundary = any(idx %in% c(1L, nrow(pr))),
    support = object$integer_support,
    support_mode = object$predictor_support
  )
  names(ans$optima)[1L] <- predictor
  class(ans) <- "agri_integer_optimum"
  ans
}

#' @export
print.agri_integer_optimum <- function(x, ...) {
  cat("agriRank integer-support optimum\n")
  cat("  Objective: ", x$objective, "\n", sep = "")
  cat("  Admissible support: {", paste(x$support, collapse = ", "), "}\n", sep = "")
  cat("  Optimal integer value(s): ", paste(x$optima[[x$predictor]], collapse = ", "), "\n", sep = "")
  cat("  Fitted response: ", format(x$best_response, digits = 6), "\n", sep = "")
  if (isTRUE(x$at_boundary)) cat("  Note: at least one optimum is at the support boundary.\n")
  invisible(x)
}

#' Summarize discrete agronomic efficiency over the integer support
#'
#' @description
#' Returns fitted response, relative response compared with the fitted maximum,
#' and finite marginal changes between adjacent admissible decisions.
#' @param object An integer-support regression fit.
#' @param fixed Named values for other covariates.
#' @export
agri_integer_efficiency <- function(object, fixed = list()) {
  .require_integer_fit(object)
  predictor <- object$integer_predictor %||% object$primary_predictor
  pr <- agri_integer_predict(object, fixed = fixed)
  y <- pr$fit
  ymax <- max(y, na.rm = TRUE)
  rel <- if (is.finite(ymax) && ymax > 0) y / ymax else rep(NA_real_, length(y))
  dprev <- c(NA_real_, diff(y))
  dxprev <- c(NA_real_, diff(pr[[predictor]]))
  dnext <- c(diff(y), NA_real_)
  dxnext <- c(diff(pr[[predictor]]), NA_real_)
  data.frame(
    integer_value = pr[[predictor]],
    fitted_response = y,
    relative_to_fitted_maximum = rel,
    marginal_gain_from_previous = dprev,
    gain_per_integer_from_previous = dprev / dxprev,
    marginal_gain_to_next = dnext,
    gain_per_integer_to_next = dnext / dxnext,
    row.names = NULL
  ) -> out
  names(out)[1L] <- predictor
  out
}

#' Find an integer agronomic decision threshold
#'
#' @description
#' Finds the smallest admissible integer satisfying a prespecified practical
#' criterion. Criteria are defined before examining p-values and are evaluated
#' only on the declared support.
#' @param object An integer-support regression fit.
#' @param criterion `fraction_of_maximum`, `gain_from_baseline`, or `marginal_gain`.
#' @param value Criterion value. For `fraction_of_maximum` it must lie in (0,1].
#' @param baseline Baseline integer for `gain_from_baseline`; defaults to the smallest support value.
#' @param fixed Named values for other covariates.
#' @export
agri_integer_threshold <- function(object,
                                   criterion = c("fraction_of_maximum", "gain_from_baseline", "marginal_gain"),
                                   value = 0.95, baseline = NULL, fixed = list()) {
  .require_integer_fit(object)
  criterion <- match.arg(criterion)
  predictor <- object$integer_predictor %||% object$primary_predictor
  pr <- agri_integer_predict(object, fixed = fixed)
  x <- pr[[predictor]]; y <- pr$fit
  if (criterion == "fraction_of_maximum") {
    if (!is.finite(value) || value <= 0 || value > 1) .agri_stop("For `fraction_of_maximum`, `value` must lie in (0,1].")
    ymax <- max(y, na.rm = TRUE)
    if (!is.finite(ymax) || ymax <= 0) .agri_stop("A fraction-of-maximum threshold requires a positive fitted maximum.")
    idx <- which(y >= value * ymax)
    target <- if (length(idx)) min(idx) else NA_integer_
    return(data.frame(
      criterion = criterion, target = value,
      integer_value = if (is.na(target)) NA_integer_ else x[target],
      fitted_response = if (is.na(target)) NA_real_ else y[target],
      threshold_response = value * ymax,
      row.names = NULL
    ))
  }
  if (criterion == "gain_from_baseline") {
    baseline <- baseline %||% min(x)
    if (!baseline %in% x) .agri_stop("`baseline` must belong to the admissible integer support.")
    ib <- match(baseline, x)
    idx <- which(x >= baseline & (y - y[ib]) >= value)
    target <- if (length(idx)) min(idx) else NA_integer_
    return(data.frame(
      criterion = criterion, target = value, baseline = baseline,
      integer_value = if (is.na(target)) NA_integer_ else x[target],
      fitted_response = if (is.na(target)) NA_real_ else y[target],
      achieved_gain = if (is.na(target)) NA_real_ else y[target] - y[ib],
      row.names = NULL
    ))
  }
  dd <- agri_integer_difference(object, order = 1L, fixed = fixed)
  idx <- which(dd$difference_per_integer <= value)
  target <- if (length(idx)) idx[1L] else NA_integer_
  data.frame(
    criterion = criterion, target = value,
    integer_value = if (is.na(target)) NA_integer_ else dd$to[target],
    marginal_gain_per_integer = if (is.na(target)) NA_real_ else dd$difference_per_integer[target],
    row.names = NULL
  )
}

#' Bootstrap the optimum over an integer decision support
#'
#' @description
#' Re-fits the selected model in each bootstrap sample and searches only the
#' original admissible integer support. When multiple integers tie within a
#' replicate, probability mass is divided equally among the tied optima.
#' @param object An integer-support regression fit.
#' @param objective `max` or `min`.
#' @param B Number of bootstrap replications.
#' @param seed Reproducible seed.
#' @param cluster Optional cluster variable; defaults to the declared agronomic block.
#' @param fixed Named values for other covariates.
#' @param tolerance Numerical tie tolerance.
#' @export
agri_integer_bootstrap <- function(object, objective = c("max", "min"),
                                   B = 499L, seed = 1, cluster = NULL,
                                   fixed = list(), tolerance = sqrt(.Machine$double.eps)) {
  .require_integer_fit(object)
  objective <- match.arg(objective)
  .agri_boot_validate(B)
  invisible(.np_refit_args(object, object$data, seq_len(nrow(object$data))))
  cexpr <- substitute(cluster)
  cval <- tryCatch(cluster, error = function(e) NULL)
  cluster_nm <- if (identical(cexpr, quote(NULL))) object$block else if (is.character(cval)) cval else .capture_names(cexpr, names(object$data))
  if (length(cluster_nm) > 1L) .agri_stop("Bootstrap currently supports at most one cluster variable.")
  support <- object$integer_support
  predictor <- object$integer_predictor %||% object$primary_predictor
  mass <- setNames(rep(0, length(support)), as.character(support))
  failures <- 0L
  ties <- integer(B)
  .seed_eval(seed, {
    for (b in seq_len(B)) {
      draw <- .bootstrap_sample(object$data, cluster = cluster_nm, relabel = FALSE, return_indices = TRUE)
      z <- tryCatch(.np_refit_rows(object, draw$data, draw$indices), error = function(e) NULL)
      if (is.null(z)) { failures <- failures + 1L; next }
      pr <- tryCatch(agri_integer_predict(z, fixed = fixed), error = function(e) NULL)
      if (is.null(pr) || !nrow(pr)) { failures <- failures + 1L; next }
      y <- pr$fit
      if (length(y) != length(support) || any(!is.finite(y)) ||
          !identical(as.numeric(pr[[predictor]]), as.numeric(support))) {
        failures <- failures + 1L; next
      }
      best <- if (objective == "max") max(y, na.rm = TRUE) else min(y, na.rm = TRUE)
      idx <- which(abs(y - best) <= tolerance * max(1, abs(best)))
      if (!length(idx)) { failures <- failures + 1L; next }
      ties[b] <- length(idx)
      vals <- as.character(pr[[predictor]][idx])
      mass[vals] <- mass[vals] + 1 / length(vals)
    }
  })
  successful <- B - failures
  prob <- if (successful > 0L) mass / successful else rep(NA_real_, length(mass))
  ans <- list(
    predictor = predictor, objective = objective, B = as.integer(B),
    successful = successful, failures = failures,
    probabilities = data.frame(integer_value = support, probability = as.numeric(prob)),
    mean_tie_size = if (successful > 0L) mean(ties[ties > 0L]) else NA_real_,
    support = support, support_mode = object$predictor_support,
    cluster = cluster_nm, seed = seed
  )
  names(ans$probabilities)[1L] <- predictor
  ans$valid_fraction <- successful / B
  ans$inference_status <- "Descriptive frequencies, conditional on successful refits."
  if (successful < 2L) .agri_stop("Fewer than two successful integer optimum refits.")
  if (successful/B < .8) .agri_warn("Less than 80% of integer optimum refits succeeded; inspect the results.")
  class(ans) <- "agri_integer_bootstrap"
  ans
}

#' @export
print.agri_integer_bootstrap <- function(x, ...) {
  cat("agriRank bootstrap distribution of the integer optimum\n")
  cat("  Objective: ", x$objective, "\n", sep = "")
  cat("  Successful refits: ", x$successful, " / ", x$B, "\n", sep = "")
  print(x$probabilities, row.names = FALSE)
  invisible(x)
}

#' Construct a bootstrap confidence set for the integer optimum
#'
#' @description
#' Constructs a highest-probability discrete set from an
#' `agri_integer_bootstrap` object. The selected support points are added in
#' descending bootstrap probability until their cumulative mass reaches the
#' requested level. The result is a set of admissible decisions, not a
#' continuous interval that would imply impossible fractional counts.
#' @param bootstrap An `agri_integer_bootstrap` object.
#' @param level Probability level.
#' @export
agri_integer_confset <- function(bootstrap, level = 0.95) {
  if (!inherits(bootstrap, "agri_integer_bootstrap"))
    .agri_stop("`bootstrap` must be produced by agri_integer_bootstrap().")
  if (!is.finite(level) || level <= 0 || level >= 1) .agri_stop("`level` must lie strictly between 0 and 1.")
  p <- bootstrap$probabilities
  if (all(!is.finite(p$probability))) .agri_stop("No successful bootstrap refits are available.")
  ord <- order(p$probability, decreasing = TRUE, na.last = NA)
  cs <- cumsum(p$probability[ord])
  nkeep <- which(cs >= level)[1L]
  keep <- ord[seq_len(nkeep)]
  predictor <- bootstrap$predictor
  vals <- sort(p[[predictor]][keep])
  ans <- list(
    predictor = predictor, level = level, values = vals,
    probability_mass = sum(p$probability[keep]),
    hull = range(vals), method = "highest_probability_discrete_set",
    probabilities = p
  )
  ans$inference_status <- "Bootstrap mass set, not a confidence set with established coverage."
  class(ans) <- "agri_integer_confset"
  ans
}

#' @export
print.agri_integer_confset <- function(x, ...) {
  cat("agriRank descriptive bootstrap mass set for an integer optimum\n")
  cat("  Level: ", format(100*x$level, digits = 4), "%\n", sep = "")
  cat("  Set: {", paste(x$values, collapse = ", "), "}\n", sep = "")
  cat("  Included bootstrap mass: ", format(x$probability_mass, digits = 4), "\n", sep = "")
  invisible(x)
}


.np_add_units <- function(p, type, x_unit = NULL, y_unit = NULL) {
  if (type %in% c("forest")) return(p)
  if (!is.null(x_unit) && !is.null(p$labels$x))
    p <- p + ggplot2::labs(x = paste0(p$labels$x, " (", x_unit, ")"))
  if (!is.null(y_unit) && !is.null(p$labels$y))
    p <- p + ggplot2::labs(y = paste0(p$labels$y, " (", y_unit, ")"))
  p
}

#' @export
agri_np_plot <- function(object, type = c("fit", "residuals", "derivative", "surface",
                                          "qq", "scale_location", "order",
                                          "efficiency", "difference", "levels", "forest"),
                         predictor = NULL, n = 200L, fixed = list(), interval = FALSE,
                         group = NULL, surface_predictors = NULL, bootstrap = NULL,
                         seed = 1, palette = c("color", "grey"),
                         x_unit = NULL, y_unit = NULL, ..., jitter = FALSE) {
  if (!inherits(object, "agri_np_reg_fit")) .agri_stop("`object` must be an agri_np_reg_fit.")
  type <- match.arg(type)
  palette <- match.arg(palette)
  if (type == "forest") return(agri_np_forest(object, bootstrap = bootstrap, seed = seed, palette = palette, ...))
  if (type == "levels") return(.np_level_plot(object, bootstrap = bootstrap, seed = seed, ...))
  p <- .np_plot_inner(object, type, predictor = predictor, n = n, fixed = fixed,
                      interval = interval, group = group,
                      surface_predictors = surface_predictors,
                      bootstrap = bootstrap, seed = seed, palette = palette,
                      jitter = jitter)
  .np_add_units(p, type, x_unit, y_unit)
}

.np_plot_inner <- function(object, type = c("fit", "residuals", "derivative", "surface",
                                           "qq", "scale_location", "order",
                                           "efficiency", "difference", "levels", "forest"),
                          predictor = NULL, n = 200L, fixed = list(), interval = FALSE,
                          group = NULL, surface_predictors = NULL, bootstrap = NULL,
                          seed = 1, palette = "color", jitter = FALSE) {
  if (!inherits(object, "agri_np_reg_fit")) .agri_stop("`object` must be an agri_np_reg_fit.")
  type <- match.arg(type)
  if (type == "levels") return(.np_level_plot(object, bootstrap = bootstrap, seed = seed))
  predictor <- predictor %||% object$primary_predictor
  if (type == "residuals") {
    dd <- data.frame(fitted = object$fitted, residual = object$residuals)
    return(ggplot2::ggplot(dd, ggplot2::aes(x = fitted, y = residual)) +
      ggplot2::geom_point() + ggplot2::geom_hline(yintercept = 0, linetype = 2) +
      ggplot2::labs(x = "Fitted value", y = "Residual") + agri_theme())
  }
  # Classical residual diagnostics. They are descriptive: agriRank never uses a
  # normality diagnostic to choose an inferential method.
  if (type == "qq") {
    r <- object$residuals[is.finite(object$residuals)]
    q <- stats::qqnorm(r, plot.it = FALSE)
    dd <- data.frame(theoretical = q$x, sample = q$y)
    return(ggplot2::ggplot(dd, ggplot2::aes(x = theoretical, y = sample)) +
      ggplot2::geom_point() +
      ggplot2::geom_qq_line(ggplot2::aes(sample = sample), inherit.aes = FALSE) +
      ggplot2::labs(x = "Theoretical quantile", y = "Residual quantile") +
      agri_theme())
  }
  if (type == "scale_location") {
    dd <- data.frame(fitted = object$fitted,
                     root_abs = sqrt(abs(object$residuals)))
    return(ggplot2::ggplot(dd, ggplot2::aes(x = fitted, y = root_abs)) +
      ggplot2::geom_point() +
      ggplot2::labs(x = "Fitted value", y = "Square root of absolute residual") +
      agri_theme())
  }
  if (type == "order") {
    dd <- data.frame(index = seq_along(object$residuals), residual = object$residuals)
    return(ggplot2::ggplot(dd, ggplot2::aes(x = index, y = residual)) +
      ggplot2::geom_point() + ggplot2::geom_line(alpha = 0.4) +
      ggplot2::geom_hline(yintercept = 0, linetype = 2) +
      ggplot2::labs(x = "Row order in the data", y = "Residual") +
      agri_theme())
  }
  if (type == "efficiency") {
    .require_integer_fit(object)
    dd <- as.data.frame(agri_integer_efficiency(object, fixed = fixed))
    xv <- names(dd)[1L]
    dd$.x <- dd[[xv]]; dd$.y <- dd$relative_to_fitted_maximum
    return(ggplot2::ggplot(dd, ggplot2::aes(x = .x, y = .y)) +
      ggplot2::geom_hline(yintercept = 0.95, linetype = 3) +
      ggplot2::geom_step(direction = "mid", alpha = 0.5) +
      ggplot2::geom_point(size = 2) +
      ggplot2::scale_x_continuous(breaks = dd$.x) +
      ggplot2::labs(x = xv, y = "Fitted response relative to the maximum") +
      agri_theme())
  }
  if (type == "difference") {
    .require_integer_fit(object)
    dd <- as.data.frame(agri_integer_difference(object, order = 1L, fixed = fixed))
    return(ggplot2::ggplot(dd, ggplot2::aes(x = to, y = difference)) +
      ggplot2::geom_col(width = 0.6) +
      ggplot2::geom_hline(yintercept = 0, linetype = 2) +
      ggplot2::scale_x_continuous(breaks = dd$to) +
      ggplot2::labs(x = predictor,
                    y = paste0("Gain in ", object$response, " from the previous decision")) +
      agri_theme())
  }
  if (type == "derivative") {
    if (!is.null(object$integer_support) && length(object$integer_support)) {
      dd <- agri_integer_difference(object, order = 1L, fixed = fixed)
      # A finite difference is defined only between admissible decisions, so it
      # is drawn as steps and points rather than as a continuous line.
      return(ggplot2::ggplot(dd, ggplot2::aes(x = to, y = difference)) +
        ggplot2::geom_step(direction = "mid", alpha = 0.5) + ggplot2::geom_point() +
        ggplot2::geom_hline(yintercept = 0, linetype = 2) +
        ggplot2::scale_x_continuous(breaks = dd$to) +
        ggplot2::labs(x = predictor, y = "Finite difference in fitted response") +
        agri_theme())
    }
    dd <- agri_np_derivative(object, predictor = predictor, n = n, fixed = fixed)
    return(ggplot2::ggplot(dd, ggplot2::aes(x = x, y = derivative)) +
      ggplot2::geom_line() + ggplot2::geom_hline(yintercept = 0, linetype = 2) +
      ggplot2::labs(x = predictor, y = "Estimated derivative") + agri_theme())
  }
  if (type == "surface") {
    grid <- .np_surface_grid(object, predictors = surface_predictors, n = min(as.integer(n), 100L), fixed = fixed)
    sp <- surface_predictors %||% object$numeric_predictors[1:2]
    pp <- agri_np_predict(object, grid)
    if (is.matrix(pp)) pp <- pp[, 1L]
    dd <- data.frame(x1 = grid[[sp[1L]]], x2 = grid[[sp[2L]]], fit = as.numeric(pp))
    return(ggplot2::ggplot(dd, ggplot2::aes(x = x1, y = x2, fill = fit)) +
      ggplot2::geom_raster() +
      ggplot2::geom_contour(data = dd, ggplot2::aes(x = x1, y = x2, z = fit), inherit.aes = FALSE) +
      ggplot2::labs(x = sp[1L], y = sp[2L], fill = object$response) + agri_theme())
  }
  if (!is.null(group)) {
    group <- as.character(group)[1L]
    if (!group %in% names(object$data)) .agri_stop("Unknown grouping variable `", group, "`.")
    lev <- if (is.factor(object$data[[group]])) levels(object$data[[group]]) else unique(as.character(object$data[[group]]))
    .one_grid <- function(g) {
      fx <- fixed; fx[[group]] <- g
      z <- .np_prediction_grid(object, predictor = predictor, n = n, fixed = fx)
      # Keep the grouping column present and correctly typed even when the
      # grouping variable is not itself a modeled predictor, so a resampling
      # band can be split back into its group curves.
      z[[group]] <- if (is.factor(object$data[[group]]))
        factor(rep(g, nrow(z)), levels = levels(object$data[[group]])) else rep(g, nrow(z))
      z
    }
    grids <- lapply(lev, .one_grid)
    dd <- do.call(rbind, lapply(grids, function(z) {
      pp <- agri_np_predict(object, z); if (is.matrix(pp)) pp <- pp[, 1L]
      data.frame(x = z[[predictor]], fit = as.numeric(pp),
                 group = as.character(z[[group]][1L]), stringsAsFactors = FALSE)
    }))
    raw <- data.frame(x = object$data[[predictor]], y = object$data[[object$response]], group = as.character(object$data[[group]]))
    pal <- .np_discrete_palette(length(lev), palette)
    p <- ggplot2::ggplot(raw, ggplot2::aes(x = x, y = y, group = group)) +
      ggplot2::geom_point(ggplot2::aes(shape = group, colour = group), alpha = 0.65) +
      ggplot2::geom_line(data = dd, ggplot2::aes(x = x, y = fit, linetype = group, colour = group), inherit.aes = FALSE) +
      ggplot2::scale_colour_manual(values = pal, name = group) +
      ggplot2::scale_fill_manual(values = pal, name = NULL) +
      ggplot2::guides(linetype = "none", fill = "none") +
      ggplot2::labs(x = predictor, y = object$response, shape = group)
    # A resampling band per group level. One bootstrap over the combined grid
    # covers every level, which keeps the refits in a single reproducible loop.
    if (!is.null(bootstrap) && !isFALSE(bootstrap)) {
      if (inherits(bootstrap, "agri_np_bootstrap")) {
        if (identical(attr(bootstrap, "target"), "coefficients"))
          .agri_stop("A coefficient bootstrap cannot be drawn as a band around a curve. Use `target = \"curve\"`.")
        bd <- as.data.frame(bootstrap)
        if (!group %in% names(bd))
          .agri_stop("A resampling band for group-specific curves must cover the grouping variable. Pass bootstrap = TRUE or a number of replications so the band is computed on the combined grid.")
      } else {
        grid_all <- do.call(rbind, lapply(lev, .one_grid))
        B_use <- if (isTRUE(bootstrap)) 499L else as.integer(bootstrap)
        bt <- agri_np_bootstrap(object, newdata = grid_all, B = B_use, seed = seed)
        bd <- as.data.frame(bt)
      }
      bd$.x <- bd[[predictor]]
      bd$.g <- as.character(bd[[group]])
      p <- p + ggplot2::geom_ribbon(
        data = bd,
        ggplot2::aes(x = .x, ymin = lower, ymax = upper, group = .g, fill = .g),
        inherit.aes = FALSE, alpha = 0.15) +
        ggplot2::labs(fill = group) +
        ggplot2::guides(fill = "none")
    }
    return(p + agri_theme())
  }
  grid <- .np_prediction_grid(object, predictor = predictor, n = n, fixed = fixed)
  pp <- if (interval) agri_np_predict(object, grid, interval = "confidence") else agri_np_predict(object, grid)
  dd <- data.frame(x = grid[[predictor]])
  if (is.data.frame(pp) && all(c("fit", "lower", "upper") %in% names(pp))) {
    dd <- cbind(dd, pp)
  } else {
    if (is.matrix(pp)) pp <- pp[, 1L]
    dd$fit <- as.numeric(pp)
  }
  raw <- data.frame(x = object$data[[predictor]], y = object$data[[object$response]])
  # An integer decision support has no meaning between admissible values, so
  # the fitted response is drawn as steps and points instead of a line that
  # would suggest a value at 3.5 plants per hill.
  discrete <- !is.null(object$integer_support) && length(object$integer_support) &&
    identical(predictor, object$integer_predictor %||% object$primary_predictor)
  p <- ggplot2::ggplot(raw, ggplot2::aes(x = x, y = y)) +
    ggplot2::geom_point(alpha = 0.65,
                        position = if (isTRUE(jitter))
                          ggplot2::position_jitter(width = 0, height = 0.02, seed = 1)
                        else "identity") +
    ggplot2::labs(x = predictor, y = object$response) + agri_theme()
  p <- if (discrete) {
    p + ggplot2::geom_step(data = dd, ggplot2::aes(x = x, y = fit),
                           inherit.aes = FALSE, direction = "mid", alpha = 0.6) +
      ggplot2::geom_point(data = dd, ggplot2::aes(x = x, y = fit),
                          inherit.aes = FALSE, shape = 4, size = 2.5) +
      ggplot2::scale_x_continuous(breaks = object$integer_support)
  } else {
    p + ggplot2::geom_line(data = dd, ggplot2::aes(x = x, y = fit), inherit.aes = FALSE)
  }
  if (all(c("lower", "upper") %in% names(dd))) {
    p <- p + ggplot2::geom_ribbon(data = dd, ggplot2::aes(x = x, ymin = lower, ymax = upper),
                                  inherit.aes = FALSE, alpha = 0.2)
  }
  # A resampling band for the engines that expose no analytic interval. Passing
  # TRUE runs a small bootstrap; passing an agri_np_bootstrap object reuses one
  # that was already computed, which is the reproducible route.
  if (!is.null(bootstrap) && !isFALSE(bootstrap)) {
    bt <- if (inherits(bootstrap, "agri_np_bootstrap")) bootstrap else
      agri_np_bootstrap(object, predictor = predictor, n = n, fixed = fixed,
                        B = if (isTRUE(bootstrap)) 499L else as.integer(bootstrap))
    if (identical(attr(bt, "target"), "coefficients"))
      .agri_stop("A coefficient bootstrap cannot be drawn as a band around a curve. Use `target = \"curve\"`.")
    bd <- as.data.frame(bt)
    bd$.x <- bd[[predictor]]
    p <- p + ggplot2::geom_ribbon(data = bd,
                                  ggplot2::aes(x = .x, ymin = lower, ymax = upper),
                                  inherit.aes = FALSE, alpha = 0.18)
  }
  p
}

#' @export
plot.agri_np_reg_fit <- function(x, ...) agri_np_plot(x, ...)

.np_surface_grid <- function(object, predictors = NULL, n = 60L, fixed = list()) {
  nums <- object$numeric_predictors
  predictors <- predictors %||% nums[seq_len(min(2L, length(nums)))]
  if (length(predictors) != 2L || !all(predictors %in% nums))
    .agri_stop("A response-surface plot requires exactly two numeric predictors.")
  n <- max(15L, as.integer(n))
  x1 <- seq(min(object$data[[predictors[1L]]], na.rm = TRUE), max(object$data[[predictors[1L]]], na.rm = TRUE), length.out = n)
  x2 <- seq(min(object$data[[predictors[2L]]], na.rm = TRUE), max(object$data[[predictors[2L]]], na.rm = TRUE), length.out = n)
  grid <- expand.grid(setNames(list(x1, x2), predictors), KEEP.OUT.ATTRS = FALSE, stringsAsFactors = FALSE)
  vars <- setdiff(unique(c(object$predictors, object$block %||% character())), predictors)
  for (v in vars) {
    val <- fixed[[v]] %||% .np_reference_value(object$data[[v]])
    if (is.factor(object$data[[v]])) grid[[v]] <- factor(rep(val, nrow(grid)), levels = levels(object$data[[v]]))
    else grid[[v]] <- rep(val, nrow(grid))
  }
  grid
}

#' Convert an agronomic nonparametric regression graphic to Plotly
#'
#' @description
#' Creates an interactive version of the editable ggplot2 regression graphic.
#' This is an exploratory communication layer and does not alter the fitted
#' model or its inferential interpretation.
#' @param object An `agri_np_reg_fit` object.
#' @param type Plot type passed to `agri_np_plot()`.
#' @param ... Additional arguments passed to `agri_np_plot()`.
#' @export
agri_np_interactive <- function(object, type = c("fit", "residuals", "derivative", "surface"), ...) {
  .require_pkg("plotly", "interactive nonparametric regression graphics")
  type <- match.arg(type)
  plotly::ggplotly(agri_np_plot(object, type = type, ...))
}

#' Bootstrap significance tests for predictors in kernel regression
#'
#' @description
#' Applies the consistent mixed-data kernel significance test implemented by
#' `np::npsigtest()` to a fitted `agriRank` kernel regression. By default,
#' scientific predictors are tested while a declared agronomic block remains in
#' the conditioning set and is not itself tested.
#' @param object An `agri_np_reg_fit` fitted with `method = "kernel"`.
#' @param variables Optional character vector of predictors to test. Defaults to
#'   the scientific predictors in the original regression formula.
#' @param joint Test the selected predictors jointly rather than separately.
#' @param B Number of bootstrap replications.
#' @param boot_method Bootstrap method accepted by `np::npsigtest()`.
#' @param boot_type Type-I or the more computationally intensive Type-II
#'   bootstrap calibration used by `np::npsigtest()`.
#' @param pivot Use the pivotal statistic.
#' @param seed Reproducible bootstrap seed.
#' @param ... Additional arguments passed to `np::npsigtest()`.
#' @export
agri_np_significance <- function(object, variables = NULL, joint = FALSE,
                                 B = 399L,
                                 boot_method = c("wild-rademacher", "wild", "iid", "pairwise"),
                                 boot_type = c("II", "I"), pivot = TRUE,
                                 seed = 42L, ...) {
  if (!inherits(object, "agri_np_reg_fit")) .agri_stop("`object` must be an agri_np_reg_fit.")
  if (!object$method %in% c("kernel", "discrete_kernel"))
    .agri_stop("`agri_np_significance()` currently requires `method = 'kernel'` or `method = 'discrete_kernel'`.")
  .require_pkg("np", "kernel regression significance testing")
  boot_method <- match.arg(boot_method)
  boot_type <- match.arg(boot_type)
  vars_used <- .predictor_names(object$formula_used)
  variables <- variables %||% object$predictors
  if (!length(variables)) .agri_stop("At least one predictor must be selected for testing.")
  bad <- setdiff(variables, vars_used)
  if (length(bad)) .agri_stop("Unknown predictor(s) for kernel significance test: ", paste(bad, collapse = ", "))
  index <- match(variables, vars_used)
  np_args <- list(
    bws = object$bandwidth,
    boot.method = boot_method,
    boot.type = boot_type,
    pivot = isTRUE(pivot),
    joint = isTRUE(joint),
    index = index,
    random.seed = as.integer(seed),
    ...
  )
  # np >= 0.80.3 renamed boot.num to B; keep older np releases usable.
  np_args[[if ("B" %in% names(formals(np::npsigtest))) "B" else "boot.num"]] <- as.integer(B)
  z <- do.call(np::npsigtest, np_args)
  attr(z, "agriRank_variables") <- variables
  attr(z, "agriRank_block_adjustment") <- object$block
  attr(z, "agriRank_note") <- paste(
    "This is a model-based bootstrap significance test for kernel regression;",
    "it is not a randomization test derived from the field-experiment allocation scheme."
  )
  # The limitation above was recorded as an attribute only, and an attribute is
  # not printed. A reader comparing this p-value with an interval from
  # agri_np_bootstrap() would have no way of seeing that the two treat the
  # declared randomization differently, so the class below puts it on screen.
  class(z) <- c("agri_np_significance", class(z))
  z
}

#' @export
print.agri_np_significance <- function(x, ...) {
  y <- x
  class(y) <- setdiff(class(y), "agri_np_significance")
  print(y, ...)
  bl <- attr(x, "agriRank_block_adjustment")
  cat("\nHow this p-value treats the design\n")
  cat("  The bootstrap here resamples rows. It is a model-based test of the\n",
      "  kernel fit, not a randomization test derived from how the treatments\n",
      "  were allocated in the field.\n", sep = "")
  if (length(bl)) {
    cat("  This fit adjusts for the block `", bl[1L], "`, and the block is in\n",
        "  the model, but whole blocks are not kept together when resampling.\n",
        "  The intervals from agri_np_bootstrap(), agri_np_levels() and\n",
        "  agri_np_optimum_test() do keep them together, so they and this\n",
        "  p-value do not rest on the same assumption. Report the difference.\n",
        sep = "")
  }
  invisible(x)
}

#' Nonparametric specification test for a prespecified Gaussian regression
#'
#' @description
#' Tests whether a prespecified linear or polynomial Gaussian regression appears
#' too restrictive relative to a mixed-data nonparametric alternative, using
#' `np::npcmstest()`. This is a model-specification diagnostic, not a procedure
#' for searching over many candidate equations and retaining the most favorable
#' p-value.
#' @param model A fitted `lm` or Gaussian `glm` object created with `x = TRUE`
#'   and `y = TRUE`.
#' @param data Optional original data frame. When omitted, the model frame is
#'   used to recover the explanatory variables whenever possible.
#' @param B Number of bootstrap replications.
#' @param distribution Bootstrap or asymptotic reference distribution.
#' @param boot_method Bootstrap method accepted by `np::npcmstest()`.
#' @param pivot Use the pivotal statistic.
#' @param density_weighted Weight the statistic by the estimated predictor density.
#' @param seed Reproducible bootstrap seed.
#' @param ... Additional kernel/bandwidth arguments passed to `np::npcmstest()`.
#' @export
agri_np_specification <- function(model, data = NULL, B = 399L,
                                  distribution = c("bootstrap", "asymptotic"),
                                  boot_method = c("wild-rademacher", "wild", "iid"),
                                  pivot = TRUE, density_weighted = TRUE,
                                  seed = 42L, ...) {
  .require_pkg("np", "nonparametric model specification testing")
  if (!inherits(model, c("lm", "glm"))) .agri_stop("`model` must inherit from lm or glm.")
  if (inherits(model, "glm") && !identical(model$family$family, "gaussian"))
    .agri_stop("`np::npcmstest()` uses residual bootstrapping and agriRank restricts this adapter to continuous Gaussian outcomes.")
  if (is.null(model$x) || is.null(model$y))
    .agri_stop("Refit the candidate model with `x = TRUE, y = TRUE` before using agri_np_specification().")
  distribution <- match.arg(distribution)
  boot_method <- match.arg(boot_method)
  form <- stats::formula(model)
  predictor_vars <- unique(all.vars(stats::delete.response(stats::terms(form))))
  mf <- tryCatch(stats::model.frame(model), error = function(e) NULL)
  source <- data %||% mf
  if (is.null(source)) .agri_stop("Could not recover predictor data; supply the original `data` explicitly.")
  source <- as.data.frame(source)
  available <- intersect(predictor_vars, names(source))
  if (!length(available)) {
    # Fall back to the non-intercept columns of the stored model matrix. This
    # preserves transformed candidates but loses original mixed-data classes.
    mm <- as.data.frame(model$x)
    keep <- setdiff(names(mm), "(Intercept)")
    if (!length(keep)) .agri_stop("No explanatory variables could be recovered from the candidate model.")
    xdat <- mm[keep]
    .agri_warn("Original predictors were not recoverable; the specification test is using columns of the stored model matrix.")
  } else {
    xdat <- source[available]
  }
  ydat <- as.numeric(model$y)
  if (nrow(xdat) != length(ydat))
    .agri_stop("Recovered predictor data and model response have different numbers of observations. Supply the exact model data after the model's missing-data handling.")
  np_args <- list(
    model = model,
    xdat = xdat,
    ydat = ydat,
    distribution = distribution,
    boot.method = boot_method,
    pivot = isTRUE(pivot),
    density.weighted = isTRUE(density_weighted),
    random.seed = as.integer(seed),
    ...
  )
  # np >= 0.80.3 renamed boot.num to B; keep older np releases usable.
  np_args[[if ("B" %in% names(formals(np::npcmstest))) "B" else "boot.num"]] <- as.integer(B)
  z <- do.call(np::npcmstest, np_args)
  attr(z, "agriRank_note") <- paste(
    "A small p-value is evidence against the prespecified parametric functional form;",
    "it is not evidence that one particular nonparametric smoother is uniquely correct."
  )
  z
}
