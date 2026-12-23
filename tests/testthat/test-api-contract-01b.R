# API return schema smoke tests; no statistical calibration is implied.
test_that("declared design and rank fit preserve public fields", {
  d <- simulate_agri("crd", seed = 3)
  x <- agri_design(yield ~ treatment, d, design = "crd")
  expect_s3_class(x, "agri_design")
  expect_true(all(c("formula", "data", "design", "response", "predictors", "terms", "block", "subject", "within", "whole_plot", "subplot", "subsubplot", "strip_a", "strip_b", "environment", "id", "quantitative", "factor_type", "call", "validation", "randomization") %in% names(x)))
  z <- np_crd(yield ~ treatment, d, method = "kruskal")
  expect_s3_class(z, "agri_rank_fit")
  expect_true(all(c("design", "response", "method", "estimand", "engine", "omnibus", "effects", "missing", "seed", "B", "resampling", "resampling_used", "estimand_source", "call") %in% names(z)))
  expect_s3_class(agri_table(z, what = "omnibus", format = "data.frame"), "data.frame")
})

test_that("regression, bootstrap and tables preserve public schemas", {
  d <- data.frame(x = 1:30, y = sin((1:30)/8) + (1:30)/10)
  f <- agri_np_regression(y ~ x, d, method = "smoothing_spline")
  expect_s3_class(f, "agri_np_reg_fit")
  expect_true(all(c("call", "formula", "formula_used", "data", "response", "predictors", "numeric_predictors", "factor_predictors", "primary_predictor", "block", "block_effect", "spatial", "coords", "design", "method", "tau", "family", "shape", "engine", "weights", "integer_predictor", "predictor_support", "integer_support", "integer_observed", "n_original", "n_omitted", "na_action", "settings", "fitted", "residuals", "metrics") %in% names(f)))
  p <- agri_table(f, what = "predictions", format = "data.frame")
  expect_true(all(c("observed", "fitted", "residual") %in% names(p)))
  expect_equal(nrow(p), nrow(f$data))
  b <- suppressWarnings(agri_np_bootstrap(f, newdata = data.frame(x = c(8, 15, 22)),
                                         B = 29, seed = 5, keep_replicates = TRUE))
  expect_s3_class(b, "agri_np_bootstrap")
  expect_true(all(c("x", "fit", "lower", "upper") %in% names(b)))
  expect_true(all(c("B", "failures", "successful", "valid_fraction", "diagnostics", "ci_method", "level", "target", "band", "response") %in% names(attributes(b))))
  expect_equal(nrow(attr(b, "diagnostics")), 29)
  expect_equal(attr(b, "successful") + attr(b, "failures"), 29)
})

test_that("coefficient bootstrap preserves named estimates and metadata", {
  skip_if_not_installed("mblm")
  d <- data.frame(x = 1:30, y = sin((1:30)/8) + (1:30)/10)
  f <- agri_np_regression(y ~ x, d, method = "theil_sen")
  b <- suppressWarnings(agri_np_bootstrap(f, target = "coefficients", B = 29, seed = 5))
  expect_s3_class(b, "agri_np_bootstrap")
  expect_true(all(c("term", "estimate", "lower", "upper") %in% names(b)))
  expect_true(all(c("B", "failures", "successful", "valid_fraction", "diagnostics", "ci_method", "level", "target", "band", "response") %in% names(attributes(b))))
})
