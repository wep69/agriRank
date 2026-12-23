test_that("regression tables do not start inference and keep parameters", {
  p <- data.frame(term="breakpoint",estimate=3.45678,lower=2,upper=4)
  f <- structure(list(model="linear_plateau",parameters=p,bootstrap=list(level=.95,method="percentile")),class="agri_np_plateau")
  z <- agri_regression_table(f,"coefficients",predictor_unit="kg/ha")
  expect_identical(z$raw,p); expect_identical(z$metadata$context$ci_level,.95)
  expect_error(agri_regression_table(f,"optimum"),"previously computed")
  d <- data.frame(dose=3,utility=8,candidate=TRUE)
  expect_identical(agri_regression_table(f,"optimum",result=d)$raw,d)
})
