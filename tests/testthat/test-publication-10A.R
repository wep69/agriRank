test_that("observations and missing counts remain explicit", {
  d <- data.frame(trt=rep(c("A","B"),each=3),y=c(1,2,NA,3,4,5))
  p <- agri_distribution_plot(d,"y","trt")
  expect_s3_class(p,"ggplot"); expect_equal(nrow(p$data),5)
  expect_match(p$labels$caption,"omitted: 1",fixed=TRUE)
  expect_silent(ggplot2::ggplot_build(p))
  expect_error(agri_distribution_plot(transform(d,y=1),"y","trt",style="violin"),"distinct")
})
