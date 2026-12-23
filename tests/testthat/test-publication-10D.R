test_that("regression plot does not refit or fabricate bands", {
  d <- data.frame(dose=1:4,fit=c(2,4,5,5),lower=c(1,3,4,4),upper=c(3,5,6,6))
  p <- agri_regression_plot(d,"dose",interval_label="95% pointwise bootstrap")
  expect_equal(p$data$fit,d$fit); expect_equal(p$data$lower,d$lower)
  expect_silent(ggplot2::ggplot_build(p))
  expect_error(agri_regression_plot(d,"dose"),"interval type")
  expect_error(agri_regression_plot(rbind(d,d),"dose",interval_label="test"),"unique")
  p <- agri_regression_plot(d[c("dose","fit")],"dose")
  expect_false("lower"%in%names(p$data))
})
test_that("stored letters are aligned to actual grid", {
  d <- expand.grid(dose=1:3,trt=c("A","B"),stringsAsFactors=FALSE)
  d$fit <- seq_len(nrow(d)); d$lower <- d$fit-.5; d$upper <- d$fit+.5
  lab <- data.frame(dose=d$dose,group=d$trt,fit=d$fit,upper=d$upper,letter="a")
  x <- structure(list(curves=d,table=lab,predictor="dose",group="trt",level=.95,caption="Conditional letters; exploratory"),class="agri_curve_cld")
  expect_silent(ggplot2::ggplot_build(agri_regression_plot(x)))
  x$table$fit[1] <- 100
  expect_error(agri_regression_plot(x),"align")
})
