test_that("plateau recovers exact linear and quadratic curves", {
 d <- data.frame(x=rep(0:6,each=3)); d$y <- 3+2*pmin(d$x,3.5)
 a <- agri_np_plateau(y~x,d)
 expect_equal(a$profile$breakpoint,3.5,tolerance=1e-5)
 expect_equal(predict(a,c(0,6)),c(3,10),tolerance=1e-5)
 d$y <- 12-.5*pmax(3.5-d$x,0)^2
 b <- agri_np_plateau(y~x,d,model="quadratic_plateau")
 expect_equal(b$profile$breakpoint,3.5,tolerance=1e-5)
 expect_error(predict(b,7),"observed support")
 expect_error(agri_np_plateau(y~x,d,weights=rep(0,nrow(d))),"positive finite")
})
test_that("plateau bootstrap retains dose strata and returns intervals", {
 d <- data.frame(x=rep(0:6,each=4)); d$y <- 3+2*pmin(d$x,3.5)+sin(seq_len(nrow(d)))*.05
 a <- agri_np_plateau(y~x,d,B=19,seed=41)
 expect_equal(a$bootstrap$summary$B_requested,19)
 expect_true(all(a$curve$lower<=a$curve$upper))
})
