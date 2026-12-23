test_that("effect intervals preserve sample sizes and RNG state", {
  d <- data.frame(g=factor(rep(c("a","b"),c(4,6))), y=c(1,2,3,4,2,3,4,5,6,7))
  f <- np_crd(y~g,d)
  set.seed(17); old <- .Random.seed
  a <- suppressWarnings(agri_effects(f,ci=TRUE,B=49,seed=11))
  b <- suppressWarnings(agri_effects(f,ci=TRUE,B=49,seed=11))
  expect_identical(.Random.seed,old); expect_identical(a,b)
  expect_true(all(a$lower >= 0 & a$upper <= 1 & a$lower <= a$upper))
  expect_true(all(a$B_valid == 49)); expect_true(all(a$lower_unweighted <= a$upper_unweighted))
  expect_error(agri_effects(f,ci=TRUE,B=1),"finite integer")
})
test_that("complete block bootstrap preserves the joint block rows", {
  d <- expand.grid(g=factor(c("a","b")), block=factor(1:5))
  d$y <- as.numeric(d$block) + 10*(d$g=="b")
  f <- np_rcbd(y~g,d,block,method="friedman")
  plan <- agriRank:::.effect_boot_plan(f,d$g)
  r <- plan$draw(); expect_equal(r[[2]]-r[[1]],rep(10,5))
  a <- suppressWarnings(agri_effects(f,ci=TRUE,B=29))
  expect_true(all(grepl("complete block",a$ci_method)))
  f$design$data$y[1] <- NA_real_
  expect_error(agri_effects(f,ci=TRUE,B=29),"complete block")
})
