test_that("ledger records invalid targets and errors jointly", {
  attempt <- agriRank:::.agri_boot_attempt
  z <- list(attempt(function() c(1,2)), attempt(function() c(3,4)),
            attempt(function() c(5,NA)), attempt(function() stop("failed")),
            attempt(function() {warning("note"); c(7,8)}))
  x <- suppressWarnings(agriRank:::.agri_boot_collect(z, 2))
  expect_equal(x$valid, c(TRUE,TRUE,FALSE,FALSE,TRUE))
  expect_true(all(is.na(x$draws[,3:4])))
  expect_equal(x$summary$B_valid, 3)
  expect_equal(x$summary$warnings, 1)
  expect_error(agriRank:::.agri_boot_collect(z,2,.8), "min_valid")
})
test_that("explicit GAM convergence flag is respected", {
  expect_error(agriRank:::.agri_boot_check_refit(list(method="gam",engine=list(converged=FALSE))), "nonconvergence")
  expect_true(agriRank:::.agri_boot_check_refit(list(method="loess",engine=list())))
})
