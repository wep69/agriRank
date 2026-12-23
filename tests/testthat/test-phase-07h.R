test_that("conditional curves use common support and aligned differences", {
  skip_if_not_installed("mgcv")
  d <- expand.grid(x=0:7,g=factor(c("A","B")),r=1:3)
  d$x[d$g=="B"] <- d$x[d$g=="B"]+2
  d$y <- 4+d$x*(1+(d$g=="B"))+sin(d$r)
  f <- agri_np_regression(y~x+g,d,method="gam",gam_structure="varying",k=4)
  z <- agri_np_group_curves(f,"x","g",n=6)
  expect_equal(z$range,c(2,7)); expect_equal(z$contrasts$estimate,z$curves$fit[1:6]-z$curves$fit[7:12])
  expect_error(agri_np_group_curves(f,"x","g",fixed=list(r=1)),"fixed value")
})
