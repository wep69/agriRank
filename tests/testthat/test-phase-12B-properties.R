test_that("relative effects preserve mathematical invariances", {
 set.seed(1202)
 for(i in 1:40) {
  g <- lapply(c(5,7,9),function(n) sample(-3:5,n,TRUE));w <- lengths(g)/sum(lengths(g));e <- .rank_mixture_effects(g)
  expect_equal(sum(w*e$weighted),.5,tolerance=1e-12);expect_equal(mean(e$unweighted),.5,tolerance=1e-12)
  expect_equal(.rank_mixture_effects(lapply(g,function(x) 7+3*x)),e,tolerance=1e-12)
  expect_equal(.rank_mixture_effects(lapply(g,sample)),e,tolerance=1e-12)
  expect_equal(.rank_mixture_effects(lapply(g,function(x) -x))$unweighted,1-e$unweighted,tolerance=1e-12)
  expect_equal(.rank_mixture_effects(lapply(g,function(x) rep(x,2)))$weighted,e$weighted,tolerance=1e-12)
 }
})
test_that("joint bootstrap streams and max statistics obey contracts", {
 set.seed(111); before <- .Random.seed
 a <- .agri_boot_run(29,42,FALSE,function(i) runif(3));expect_identical(.Random.seed,before)
 b <- .agri_boot_run(29,42,FALSE,function(i) runif(3));expect_identical(a,b)
 d <- matrix(c(1,2,3,4,5,6,7,8,9,10),nrow=2); p <- rowMeans(d);z <- .agri_fixed_max_band(p,d,null=c(0,0));expect_true(all(z$p_adjusted>=z$p_value));expect_true(all(z$lower<=p & z$upper>=p))
})
test_that("multisession and serial streams agree when optional tools are installed", {
 skip_if_not_installed("future");skip_if_not_installed("future.apply")
 old <- future::plan();on.exit(future::plan(old));future::plan(future::multisession,workers=2)
 a <- .agri_boot_run(19,55,FALSE,function(i) stats::rnorm(5));b <- .agri_boot_run(19,55,TRUE,function(i) stats::rnorm(5));expect_identical(a,b)
})
