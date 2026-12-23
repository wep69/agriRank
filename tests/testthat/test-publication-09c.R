test_that("contrasts keep raw and adjusted values separate", {
  d <- data.frame(group1="A",group2="B",p_value=.0004,p_adjusted=.0123,adjustment_family="f1")
  z <- agri_comparison_table(d)
  expect_identical(z$raw,d); expect_identical(z$display$p_value,"<0.001")
  expect_identical(z$display$p_adjusted,"0.012")
  expect_error(agri_comparison_table(d,layout="wide"),"directional CLD")
})
test_that("three alphabets remain attached to the original long rows", {
  d <- expand.grid(A=c("A1","A2"),B=c("B1","B2"),C=c("C1","C2"),stringsAsFactors=FALSE)
  d$median <- seq_len(nrow(d)); d$q1 <- d$median-1; d$q3 <- d$median+1
  d$letters_combined <- paste("a","A",intToUtf8(945),sep=" | ")
  x <- structure(list(table=d,factors=c("A","B","C"),caption="Conditional letters",comparisons=data.frame(),alpha=.05),class="agri_factorial_cld")
  z <- agri_comparison_table(x,layout="wide")
  expect_identical(z$raw,d); expect_equal(nrow(z$display),4)
  expect_true(all(grepl(intToUtf8(945),z$display[[3]],fixed=TRUE)))
})
