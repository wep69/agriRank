test_that("bootstrap then imputation validates incomplete independent data", {
 skip_if_not_installed("mice")
 d <- data.frame(x=rep(1:8,each=4),y=rep(1:8,each=4)+rep(c(-1,0,1,2),8))
 expect_error(agri_np_boot_impute(y~x,d,data.frame(x=2:7),B=9),"No missing")
 d$y[c(2,10,18)] <- NA
 z <- agri_np_boot_impute(y~x,d,data.frame(x=2:7),method="smoothing_spline",B=19,m=3)
 expect_equal(nrow(z$table),6L); expect_equal(z$m,3)
 expect_true(all(is.finite(z$table$estimate)))
})
