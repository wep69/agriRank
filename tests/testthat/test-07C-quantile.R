test_that("nonlinear quantile validates tau and starting parameters", {
 d <- data.frame(x=1:10,y=1:10)
 expect_error(agri_np_nonlinear_quantile(y~a*x,d,c(a=1),tau=1),"tau")
 expect_error(agri_np_nonlinear_quantile(y~a*x,d,c(x=1)),"Starting parameters")
})
