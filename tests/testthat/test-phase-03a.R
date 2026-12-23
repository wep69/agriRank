test_that("field IDs and blocking declarations are checked", {
  d <- data.frame(y=1:6, trt=rep(c("a","b"),3), block=rep(1:3,each=2), id=1:6)
  x <- agri_design(y~trt,d,"rcbd",block=block,id=id)
  expect_true(x$validation$ok)
  expect_true(agriRank:::.agri_complete_oneway_block(x,"y"))
  expect_false(agriRank:::.agri_complete_oneway_block(agri_design(y~trt,rbind(d,d),"rcbd",block=block),"y"))
  d$id[2] <- d$id[1]
  expect_false(agri_design(y~trt,d,"rcbd",block=block,id=id)$validation$ok)
  expect_false(agri_design(y~trt,d,"crd",block=block)$validation$ok)
  expect_false(agri_design(y~trt+block,d,"rcbd",block=block)$validation$ok)
  expect_error(agri_rank(x,response="other"),"declared")
})

test_that("blocked factorial ART preserves block in the formula", {
  skip_if_not_installed("ARTool")
  d <- expand.grid(A=factor(1:2),B=factor(1:2),block=factor(1:5))
  set.seed(31); d$y <- rnorm(nrow(d)) + as.integer(d$block)
  x <- agri_design(y~A*B,d,"factorial",block=block)
  fit <- agri_rank(x,method="ART")
  expect_true("(1|.agri_block)" %in% fit$engine$randomization_terms)
})
