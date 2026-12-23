test_that("singleton bootstrap never draws fictitious numeric values", {
  a <- agriRank:::.pair_effect(10, 5, B = 25, seed = 9)
  expect_equal(unname(a[c("A", "lower", "upper")]), rep(1, 3))
  b <- agriRank:::.pair_effect(10, c(10, 10), B = 25, seed = 9)
  expect_equal(unname(b[c("A", "lower", "upper")]), rep(.5, 3))
})

test_that("pooled effect is neutral for ties and sample-size weighted", {
  d <- data.frame(trt = factor(rep(c("a", "b"), c(2, 4))), y = rep(5, 6))
  fake <- structure(list(design = list(data = d, predictors = "trt"),
                         response = "y", estimand = "relative_effect"), class = "agri_rank_fit")
  expect_equal(agri_effects(fake)$relative_effect, c(.5, .5))
  fake$design$data$y <- c(1, 2, 2, 3, 4, 5)
  dd <- fake$design$data
  a <- agri_effects(fake)
  oracle <- vapply(levels(dd$trt), function(g) {
    v <- outer(dd$y[dd$trt == g], dd$y, "-")
    mean(v > 0) + .5 * mean(v == 0)
  }, numeric(1))
  expect_equal(a$relative_effect, unname(oracle))
  expect_equal(weighted.mean(a$relative_effect, a$n), .5)
})

test_that("replacement-response refit preserves observation weights", {
  d <- data.frame(x = 1:30, y = sin((1:30)/8) + (1:30)/10)
  w <- rep(c(1, 4), 15)
  f <- agri_np_regression(y ~ x, d, method = "smoothing_spline", weights = w)
  d$y <- d$y + cos(d$x)
  a <- agriRank:::.np_refit_y(f, d$y)
  b <- agri_np_regression(y ~ x, d, method = "smoothing_spline", weights = w)
  expect_s3_class(a, "agri_np_reg_fit")
  expect_equal(a$weights, w)
  expect_equal(a$fitted, b$fitted, tolerance = 1e-8)
  expect_error(agri_np_effect_test(f, B = NA_real_), "finite integer")
  expect_error(agri_np_shape_test(f, B = 1), "finite integer")
})

test_that("joint bootstrap aligns weights with the same sampled rows", {
  d <- data.frame(x = rep(1:12, 2), y = sin(rep(1:12, 2)/3),
                  z = cos(rep(1:12, 2)/4))
  w <- seq_len(nrow(d)); B <- 12L; seed <- 42L
  a <- suppressWarnings(agri_np_multiresponse(cbind(y, z) ~ x, d,
       method = "smoothing_spline", weights = w, B = B, seed = seed, n = 20L))
  grid <- agriRank:::.np_prediction_grid(a$fits[[1L]], predictor = "x", n = 20L)
  streams <- agriRank:::.agri_substreams(seed, B)
  expected <- t(vapply(seq_len(B), function(b) {
    draw <- agriRank:::.agri_on_stream(streams[[b]],
      agriRank:::.bootstrap_sample(d, return_indices = TRUE, relabel = FALSE))
    vapply(c("y", "z"), function(r) {
      f <- agri_np_regression(reformulate("x", r), draw$data,
                              method = "smoothing_spline", weights = w[draw$indices])
      grid$x[agriRank:::.opt_index(as.numeric(agri_np_predict(f, grid)), "max")]
    }, numeric(1))
  }, numeric(2)))
  expect_equal(unname(as.matrix(a$replicates)), unname(expected))
})
