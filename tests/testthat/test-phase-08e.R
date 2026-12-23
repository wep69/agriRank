
test_that("publication tables and figures reuse the same letters and facet third factor", {
  skip_if_not_installed("multcompView")
  d <- expand.grid(A=factor(c("a","b")),B=factor(c("x","y")),C=factor(c("i","j")),r=1:8)
  set.seed(85); d$y <- rnorm(nrow(d))+as.numeric(d$A)
  f <- structure(list(design=agri_design(y~A*B*C,d,"factorial"),response="y",method="rankFD",estimand="relative_effect"),class="agri_rank_fit")
  z <- agri_factorial_cld(f); t <- agri_cld_table(z,decimal_mark=","); w <- agri_cld_table(z,layout="wide")
  expect_identical(t$letters_combined,z$table$letters_combined); expect_equal(nrow(w),4L)
  expect_true(all(mapply(grepl,z$table$letters_combined,t$display,MoreArgs=list(fixed=TRUE))))
  g <- agri_cld_plot(z); expect_s3_class(g,"ggplot"); expect_equal(nrow(ggplot2::ggplot_build(g)$layout$layout),2L)
  expect_equal(nrow(ggplot2::ggplot_build(agri_plot(f,"interaction"))$layout$layout),2L)
})
