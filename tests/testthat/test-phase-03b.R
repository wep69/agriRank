test_that("factorial layout and complete interaction structure are distinct", {
  d <- expand.grid(A=1:2,B=1:2,C=1:3,rep=1:3); d$y <- seq_len(nrow(d))
  x <- agri_design(y~A*B*C,d,"factorial")
  expect_true(agriRank:::.agri_full_factorial(x))
  expect_false(agriRank:::.agri_full_factorial(agri_design(y~A*B+A*C,d,"factorial")))
  dd <- agriRank:::.agri_factorial_backend_data(x,"y","test")
  expect_true(all(vapply(dd[c("A","B","C")],is.factor,logical(1))))
  d$y[d$A==1 & d$B==1 & d$C==1] <- NA
  expect_error(agriRank:::.agri_factorial_backend_data(agri_design(y~A*B*C,d,"factorial"),"y","test"),"every crossed")
  q <- agri_design(y~A*B*C,d,"factorial",quantitative=C)
  expect_error(agriRank:::.agri_factorial_backend_data(q,"y","test"),"quantitative")
})

test_that("quantitative axes do not generate Cartesian factorial warnings", {
  d <- data.frame(y=1:100,A=rep(c("a","b"),50),dose=1:100)
  x <- agri_design(y~A*dose,d,"factorial",quantitative=dose)
  expect_false("empty_factorial_cell" %in% x$validation$problems$code)
})
