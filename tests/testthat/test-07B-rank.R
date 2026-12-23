test_that("median slope and rank adapter validate structure", {
 d <- data.frame(x=rep(1,8),y=1:8)
 expect_error(agri_np_regression(y~x,d,method="theil_sen"),"distinct")
 d$x <- 1:8; d$z <- d$x
 expect_error(agri_np_regression(y~I(x^2),d,method="siegel"),"cannot preserve")
 expect_error(agri_rank_linear(y~x+z,d),"full-rank")
})
