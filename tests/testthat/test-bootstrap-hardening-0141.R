test_that("row and cluster draws preserve source indices and weights", {
  d <- data.frame(id = 1:8, block = rep(letters[1:4], each = 2))
  set.seed(19)
  for (cl in list(NULL, "block")) {
    b <- agriRank:::.bootstrap_sample(d, cl, relabel = FALSE, return_indices = TRUE)
    expect_equal(b$data$id, d$id[b$indices])
    if (!is.null(cl)) expect_true(all(table(b$data$block) %% 2 == 0))
  }
})

test_that("bootstrap budgets and target intervals are validated", {
  expect_error(agriRank:::.agri_boot_validate(1), "finite integer")
  expect_error(agriRank:::.agri_boot_validate(9, level = 1), "strictly")
  expect_error(agriRank:::.agri_boot_validate(9, min_valid = 1.2), "proportion")
  d <- data.frame(x = 1:30, y = sin((1:30)/8) + (1:30)/10)
  f <- agri_np_regression(y ~ x, d, method = "smoothing_spline", weights = rep(c(1, 3), 15))
  grid <- data.frame(x = c(8, 15, 22))
  a <- suppressWarnings(agri_np_bootstrap(f, newdata = grid, B = 29, seed = 5, keep_replicates = TRUE))
  b <- suppressWarnings(agri_np_bootstrap(f, newdata = grid, B = 29, seed = 5, ci_method = "basic"))
  expect_equal(b$lower, 2 * a$fit - a$upper)
  expect_equal(b$upper, 2 * a$fit - a$lower)
  expect_equal(nrow(attr(a, "diagnostics")), 29)
  expect_equal(attr(a, "successful") + attr(a, "failures"), 29)
  expect_equal(sum(attr(a, "diagnostics")$status == "valid"), attr(a, "successful"))
})

test_that("CLD refuses undefined and duplicate pair comparisons", {
  skip_if_not_installed("multcompView")
  p <- data.frame(group1 = c("a", "a", "b"), group2 = c("b", "c", "c"), p_adjusted = c(.2, NA, .01))
  expect_error(agri_cld(p), "undefined")
  p$p_adjusted[2] <- .2
  p$group1[2] <- "b"; p$group2[2] <- "a"
  expect_error(agri_cld(p), "duplicate")
})
