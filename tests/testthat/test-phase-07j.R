test_that("GLS correlation respects independent groups and unique coordinates", {
  skip_if_not_installed("nlme")
  set.seed(21)
  d <- expand.grid(time=0:5,plot=factor(1:12)); d$y <- 3+d$time+rep(rnorm(12),each=6)+rnorm(nrow(d))
  expect_error(agri_reg_correlated(y~time,d,coordinates="time"),"identifier")
  expect_error(agri_reg_correlated(y~time,rbind(d,d[1,]),group="plot",coordinates="time"),"Duplicate")
  f <- agri_reg_correlated(y~time,d,group="plot",coordinates="time")
  expect_s3_class(f,"gls"); expect_s3_class(f$modelStruct$corStruct,"corCAR1")
  expect_equal(length(stats::predict(f,d)),nrow(d))
})
test_that("longitudinal smooth time does not linearize the dose", {
  skip_if_not_installed("mgcv")
  d <- expand.grid(time=0:5,plot=factor(1:12)); d$dose <- rep(rep(0:5,each=2),each=6)
  d$y <- 5+sin(d$dose)+sqrt(d$time)+as.numeric(d$plot)/10+sin(seq_len(nrow(d)))/10
  f <- agri_np_longitudinal(y~dose,d,subject="plot",time="time",k=4)
  expect_match(paste(deparse(f$formula_used),collapse=" "),"s\\(dose")
  expect_match(paste(deparse(f$formula_used),collapse=" "),"s\\(time")
})
