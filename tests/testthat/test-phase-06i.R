test_that("derivative bootstrap uses aligned finite differences", {
 d <- data.frame(x=rep(1:8,each=3)); d$y <- 2*d$x+rep(c(-1,0,1),8)
 f <- agri_np_regression(y~x,d,method="smoothing_spline")
 z <- agri_np_derivative_bootstrap(f,B=29,n=10,simultaneous=FALSE,keep_replicates=TRUE)
 expect_equal(z$table$derivative,rep(2,10),tolerance=.01)
 expect_equal(dim(z$replicates),c(10L,29L))
 expect_error(agri_np_derivative_bootstrap(f,B=9,h=0),"step")
})
