test_that("surface feasibility excludes unobserved corners", {
  d <- data.frame(x=c(0,2,0),z=c(0,0,2))
  g <- data.frame(x=c(0,1,2,1.5),z=c(0,1,2,.6))
  expect_identical(agriRank:::.agri_surface_hull(d,g),c(TRUE,TRUE,FALSE,FALSE))
  skip_if_not_installed("mgcv")
  d <- expand.grid(x=0:5,z=0:5,r=1:3); d <- subset(d,x+z<=5)
  d$y <- 12-(d$x-2)^2-(d$z-2)^2+sin(d$r)*.1
  f <- agri_np_regression(y~x+z,d,method="gam",k=4)
  z <- agri_np_surface_candidates(f,c("x","z"),support="hull",n=8,price_ratios=c(z=.4,x=.2))
  expect_true(all(z$table$x+z$table$z<=5+1e-8))
  expect_equal(z$table$utility,z$table$fit-.2*z$table$x-.4*z$table$z)
  expect_true(any(z$table$point_optimal))
})
