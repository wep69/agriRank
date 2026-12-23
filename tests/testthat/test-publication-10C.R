test_that("forest displays use stored limits and explicit null", {
  d <- data.frame(target=c("A","B"),estimate=c(.4,.6),lower=c(.3,.7),upper=c(.5,.8))
  p <- agri_effect_plot(d,reference=.5,interval_label="95% percentile; exploratory")
  expect_equal(p$data$lower,d$lower); expect_equal(p$data$estimate,d$estimate)
  expect_silent(ggplot2::ggplot_build(p))
  expect_error(agri_effect_plot(d),"interval type")
  expect_error(agri_effect_plot(transform(d,upper=0),interval_label="test"),"ordered")
  expect_error(agri_effect_plot(rbind(d,d),interval_label="test"),"unique")
})
