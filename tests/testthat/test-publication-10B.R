test_that("three alphabets and observed cells align without recalculation", {
  t <- expand.grid(A=c("a1","a2"),B=c("b1","b2"),C=c("c1","c2"),stringsAsFactors=FALSE)
  t$cell <- as.character(seq_len(nrow(t))); t$median <- seq_len(nrow(t)); t$q1 <- t$median-.2; t$q3 <- t$median+.2
  t$letter_1 <- "a"; t$letter_2 <- "A"; t$letter_3 <- "\u03b1"; t$letters_combined <- "a | A | \u03b1"
  x <- structure(list(table=t,observed=data.frame(cell=t$cell,value=t$median),factors=c("A","B","C"),response="Yield",caption="Conditional letters; not equivalence."),class="agri_factorial_cld")
  p <- agri_factorial_plot(x,letters="third")
  expect_identical(p$data$.lab,t$letter_3); expect_equal(nrow(p$data),8)
  expect_silent(ggplot2::ggplot_build(p)); expect_identical(x$table,t)
})
