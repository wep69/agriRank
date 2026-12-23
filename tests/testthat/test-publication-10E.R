test_that("derivatives are plotted from stored values only", {
  d <- data.frame(dose=3:1, derivative=c(-1,0,1),lower=c(-2,-1,0),upper=c(0,1,2))
  g <- agri_derivative_plot(d,"dose",interval_label="Illustrative limits")
  expect_s3_class(g,"ggplot"); expect_equal(g$data$.x,1:3)
  expect_equal(g$data$derivative,c(1,0,-1))
  expect_error(agri_derivative_plot(d,"dose"),"interval method")
  expect_error(agri_derivative_plot(rbind(d,d),"dose"),"distinct")
  d$lower[1] <- 3
  expect_error(agri_derivative_plot(d,"dose",interval_label="limits"),"ordered")
})
