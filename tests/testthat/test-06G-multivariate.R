test_that("multivariate bootstrap uses identical draws for monotone responses", {
 d <- expand.grid(block=1:7,trt=c("A","B")); d$y <- d$block+as.numeric(d$trt=="B"); d$z <- 2*d$y
 a <- agri_multivariate_bootstrap(d,c("y","z"),"trt",block="block",B=29,keep_replicates=TRUE,simultaneous=TRUE)
 expect_equal(a$replicates[1:2,],a$replicates[3:4,]); expect_equal(dim(a$covariance),c(4L,4L))
 expect_equal(a$table$lower[1:2],a$table$lower[3:4])
 d$z[1] <- NA_real_; expect_error(agri_multivariate_bootstrap(d,c("y","z"),"trt",B=19),"Finite")
})
