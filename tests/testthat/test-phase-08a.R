
test_that("CLD membership represents nontransitive nonsignificance", {
  skip_if_not_installed("multcompView")
  q <- data.frame(group1=c("A-1","A-1","B"),group2=c("B","C","C"),p_adjusted=c(.2,.01,.2))
  m <- .cld_matrix(q,c("A-1","B","C")); z <- .cld_verified_membership(m)$membership
  expect_equal(unname(tcrossprod(1L*z)>0),unname(!m))
  expect_error(.cld_matrix(q[1,,drop=FALSE],c("A-1","B","C")),"all expected pairs")
  q$p_adjusted[1] <- NA_real_; expect_error(.cld_matrix(q,c("A-1","B","C")),"Undefined")
})
