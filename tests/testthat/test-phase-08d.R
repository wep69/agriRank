
test_that("curve letters use joint contrast bands rather than pointwise curve overlap", {
  skip_if_not_installed("mgcv"); skip_if_not_installed("multcompView")
  set.seed(84); d <- expand.grid(x=0:7,g=factor(c("A","B")),r=1:12)
  d$y <- 4+d$x*(1+(d$g=="B"))+rnorm(nrow(d),sd=.3)
  f <- agri_np_regression(y~x+g,d,method="gam",gam_structure="varying",k=4)
  z <- agri_np_curve_cld(f,"x","g",n=5,indices=c(2,4),B=39,seed=7)
  expect_equal(nrow(z$table),4L); expect_match(z$caption,"Exploratory")
  for(dose in unique(z$table$dose)) {
    q <- z$contrasts[z$contrasts$predictor==dose,]; t <- z$table[z$table$dose==dose,]
    expect_equal(t$letter[1]==t$letter[2],!(q$lower>0|q$upper<0))
  }
})
