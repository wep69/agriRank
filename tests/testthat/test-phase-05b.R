test_that("shared bootstrap indices preserve strata, clusters and weights", {
  d <- data.frame(id = 1:12, a = rep(1:3, each = 4), b = rep(1:2, each = 2, times = 3))
  set.seed(18)
  for (method in c("cases", "stratified", "cluster", "hierarchical")) {
    p <- agriRank:::.agri_boot_plan(d, method, strata = if (method == "stratified") "a" else NULL,
        cluster = if (method %in% c("cluster", "hierarchical")) "a" else NULL,
        unit = if (method == "hierarchical") "b" else NULL)
    for (j in 1:20) {
      x <- agriRank:::.agri_boot_draw(p)
      expect_equal(sum(x$frequencies), length(x$indices))
      expect_equal(x$frequencies, tabulate(x$indices, nrow(d)))
      if (method == "stratified") expect_equal(as.integer(table(d$a[x$indices])), rep(4L, 3))
      if (method == "cluster") expect_true(all(vapply(split(x$indices, x$cluster_instance), function(i) length(i) == 4L && length(unique(d$a[i])) == 1L, logical(1))))
      if (method == "hierarchical") expect_true(all(vapply(split(x$indices, interaction(x$cluster_instance, x$unit_instance)), function(i) length(i) == 2L && length(unique(d$b[i])) == 1L && length(unique(d$a[i])) == 1L, logical(1))))
      expect_equal(agriRank:::.agri_boot_observation_weights(d$id, x$indices, nrow(d)), d$id[x$indices])
    }
  }
  for (law in c("rademacher", "webb")) {
    p <- agriRank:::.agri_boot_plan(d, "wild", cluster = "a", multiplier = law)
    x <- agriRank:::.agri_boot_draw(p)
    expect_true(all(vapply(split(x$multipliers, d$a), function(z) length(unique(z)) == 1L, logical(1))))
  }
  expect_error(agriRank:::.agri_boot_observation_weights(1:2, 1:3, 3), "aligned")
})
