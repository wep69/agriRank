test_that("weighted and equal-cell mixtures agree with direct pair probabilities", {
  g <- list(c(1,2), c(2,3,4,5))
  z <- agriRank:::.rank_mixture_effects(g)
  M <- outer(seq_along(g), seq_along(g), Vectorize(function(i,j) {
    d <- outer(g[[i]], g[[j]], "-"); mean(d > 0) + .5*mean(d == 0)
  }))
  expect_equal(z$weighted, as.numeric(M %*% (lengths(g)/sum(lengths(g)))))
  expect_equal(z$unweighted, rowMeans(M))
  expect_equal(mean(z$unweighted), .5)
  expect_false(isTRUE(all.equal(z$weighted, z$unweighted)))
  expect_true(all(is.na(agriRank:::.rank_mixture_effects(c(g,list(numeric())))$unweighted)))
})
test_that("native relative effects do not replace a distribution declaration", {
  d <- data.frame(g = factor(c("a","b")), y = c(1,2))
  f <- structure(list(design=list(data=d,predictors="g"),response="y",
    estimand="distribution", engine=list(effects=data.frame(relative_marginal_effect=.5))), class="agri_rank_fit")
  expect_false("relative_marginal_effect" %in% names(agri_effects(f)))
  f$estimand <- "location_shift"
  expect_error(agri_effects(f), "location shift")
})
