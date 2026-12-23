test_that("bootstrap plans reject incompatible structures", {
  d <- data.frame(a = rep(1:3, each = 4), b = rep(1:2, each = 2, times = 3), s = rep(1:2, 6))
  p <- agriRank:::.agri_boot_plan(d, "hierarchical", cluster = "a", unit = "b")
  expect_equal(p$n_units, 3L)
  expect_equal(lengths(p$nested), rep(2L, 3))
  expect_error(agriRank:::.agri_boot_plan(d, "cases", cluster = "a"), "discard")
  expect_error(agriRank:::.agri_boot_plan(d, "cluster", cluster = "a", strata = "s"), "crosses")
  expect_error(agriRank:::.agri_boot_plan(d, "hierarchical", cluster = "a"), "nested")
  expect_error(agriRank:::.agri_boot_plan(d[1:4, ], "cluster", cluster = "a"), "two independent")
  d$a[1] <- NA
  expect_error(agriRank:::.agri_boot_plan(d, "cluster", cluster = "a"), "Invalid")
})
