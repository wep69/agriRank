
test_that("dual alphabets use all expected strata and preserve direction", {
  skip_if_not_installed("multcompView")
  d <- expand.grid(A=factor(c("a","b","c")),B=factor(c("x","y")),r=1:6)
  set.seed(81); d$y <- rnorm(nrow(d)) + as.numeric(d$A)
  f <- structure(list(design=agri_design(y~A*B,d,"factorial"),response="y",method="rankFD",estimand="relative_effect"),class="agri_rank_fit")
  z <- agri_factorial_cld(f); expect_equal(nrow(z$table),6L)
  expect_true(all(grepl("^[a-z0-9 ]+$",z$table$letter_1)))
  expect_true(all(grepl("^[A-Z0-9 ]+$",z$table$letter_2)))
  expect_equal(z$comparisons$p_adjusted,p.adjust(z$comparisons$p_value,"holm"))
  expect_error(.factorial_cld_grid(z$table[c("A","B")],z$comparisons[-1,],c("A","B"),.05),"all expected pairs")
})
