test_that("constant null preserves weighted fixed block means", {
  x <- list(data=data.frame(b=c(1,1,2,2)),block="b",block_effect="fixed",weights=c(1,3,1,1))
  expect_equal(.np_constant_null(x,c(1,5,6,8))$fitted,c(4,4,7,7))
  x$block_effect <- "shrunk"
  expect_error(.np_constant_null(x,c(1,5,6,8)),"specific adapter")
})
test_that("restricted null uses aligned residuals and joint block multipliers", {
  x <- list(data=data.frame(b=c(1,1,2,2),y=c(2,3,5,6)),response="y",block="b",
     family=stats::gaussian(),method="gam",spatial="none")
  f <- list(fitted=c(1,1,4,4))
  a <- .np_wild_null(x,f,"b",20,1,FALSE,function(y) {
    z <- (y-f$fitted)/(x$data$y-f$fitted)
    stopifnot(z[1]==z[2],z[3]==z[4]); sum(y)
  })
  expect_equal(attr(a,"bootstrap_summary")$B_valid,20L)
  expect_error(.np_wild_null(x,f,NULL,20,1,FALSE,sum),"block dependence")
  expect_error(.np_wild_null(x,f,"b",20,1,FALSE,function(y) NA_real_),"Fewer than two")
})
