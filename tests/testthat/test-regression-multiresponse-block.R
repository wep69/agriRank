test_that("block bootstrap evaluates each refit at an observed block level", {
  skip_if_not_installed("mgcv")
  set.seed(1)
  mv <- expand.grid(N = seq(0, 200, 50), block = factor(1:5))
  mv$yield <- 3 + 0.040 * mv$N - 0.00020 * mv$N^2 +
    as.numeric(mv$block) * 0.2 + stats::rnorm(nrow(mv), 0, 0.15)
  mv$protein <- 9 + 0.026 * mv$N - 0.00009 * mv$N^2 +
    as.numeric(mv$block) * 0.1 + stats::rnorm(nrow(mv), 0, 0.15)

  mr <- suppressWarnings(agri_np_multiresponse(
    cbind(yield, protein) ~ N, mv, block = block, B = 19, seed = 1,
    n = 20, k = 4))

  expect_identical(as.integer(mr$bootstrap_summary$B_valid), 19L)
  expect_true(all(mr$optima$replicates == 19L))
  expect_true(all(is.finite(mr$optima$lower) & is.finite(mr$optima$upper)))

  unused <- factor(c("b", "b"), levels = c("a", "b"))
  expect_identical(agriRank:::.np_reference_value(unused), "b")
})
