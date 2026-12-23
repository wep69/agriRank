test_that("regression rejects unsupported data and formula semantics", {
 d <- data.frame(x=1:10,y=1:10)
 expect_error(agri_np_regression(y~x,d,method="smoothing_spline",weights=c(-1,rep(1,9))),"nonnegative")
 expect_error(agri_np_regression(log(y)~x,d,method="smoothing_spline"),"untransformed")
 expect_error(agri_np_regression(y~I(x^2),d,method="smoothing_spline"),"rebuilds")
 expect_error(agri_np_regression(y~x,d,method="smoothing_spline",family=stats::poisson()),"family/link")
 d$x[1] <- Inf
 expect_error(agri_np_regression(y~x,d,method="smoothing_spline"),"incomplete")
 f <- suppressWarnings(agri_np_regression(y~x,d,method="smoothing_spline",na_action="complete"))
 expect_equal(nrow(f$data),9L)
})
