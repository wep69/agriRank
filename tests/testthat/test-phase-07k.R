test_that("CV subsets training weights and records every held-out row", {
  d <- data.frame(x=rep(0:9,each=3)); d$y <- 3+d$x+sin(seq_len(nrow(d)))/10
  z <- agri_np_compare(y~x,d,methods="smoothing_spline",weights=seq_len(nrow(d)),kfold=3)
  expect_true(z$eligible); expect_equal(z$coverage,1); expect_equal(z$n,nrow(d))
  expect_equal(nrow(attr(z,"predictions")),nrow(d)); expect_equal(sum(attr(z,"fold_diagnostics")$n_test),nrow(d))
  expect_error(agri_np_compare(y~x,d,methods="loess",weights=1),"weights")
  expect_error(agriRank:::.np_cv_folds(data.frame(b=c(1,2,2)),"b",2,1),"two observations")
})
test_that("finite-grid decisions retain plateau ties and cost scenarios", {
  d <- data.frame(x=rep(0:7,each=3)); d$y <- 2+3*pmin(d$x,4)
  f <- agri_np_plateau(y~x,d)
  z <- agri_dose_decision(f,0:7,c(agronomic=0,high=4))
  expect_equal(z$optima$dose[z$optima$scenario=="agronomic"],4:7,tolerance=1e-6)
  expect_equal(z$optima$dose[z$optima$scenario=="high"],0)
  expect_error(agri_dose_decision(f,8),"support")
})
