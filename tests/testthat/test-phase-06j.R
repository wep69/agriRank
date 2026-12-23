test_that("optimum set retains the estimated best and accounts for mass", {
 d <- data.frame(x=rep(1:8,each=3)); d$y <- 20-(d$x-4)^2+rep(c(-1,0,1),8)
 f <- agri_np_regression(y~x,d,method="smoothing_spline")
 z <- agri_np_optimum_set(f,data.frame(x=1:8),B=29)
 expect_true(all(z$table$candidate[z$table$point_optimal]))
 expect_equal(sum(z$table$bootstrap_frequency),1)
 expect_error(agri_np_optimum_set(f,data.frame(x=1:8),price_ratio=-1,cost_predictor="x",B=9),"Economic")
})
