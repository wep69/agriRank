test_that("bootstrap tables preserve original estimates and reconcile counts", {
  d <- data.frame(estimate=2,lower=1,upper=3,B_requested=100L,B_valid=90L)
  attr(d,"diagnostics") <- data.frame(replicate=1:100,status=c(rep("valid",90),rep("refit",10)))
  expect_identical(agri_bootstrap_table(d)$raw,d)
  s <- agri_bootstrap_table(d,"summary")$raw
  expect_equal(s$B_failed,10); expect_equal(s$valid_fraction,.9)
  expect_equal(nrow(agri_bootstrap_table(d,"replications")$raw),100)
  expect_error(agri_bootstrap_table(transform(d,B_valid=101),"summary"),"Invalid replication counts")
  expect_error(agri_bootstrap_table(data.frame(estimate=1)),"No bootstrap provenance")
})
