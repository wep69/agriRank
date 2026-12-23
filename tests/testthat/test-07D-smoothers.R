test_that("smoothers validate support and tuning", {
 d <- data.frame(x=rep(1:3,each=4),y=1:12)
 expect_error(agri_np_regression(y~x,d,method="smoothing_spline"),"four distinct")
 expect_error(agri_np_regression(y~x,d,method="loess",span=0),"positive span")
 expect_error(agri_np_regression(y~x,d,method="loess",degree=3),"degree")
})
