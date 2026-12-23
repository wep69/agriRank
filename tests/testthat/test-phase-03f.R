test_that("missingness is reported without deleting rows or changing old denominators", {
  d <- expand.grid(time=factor(1:3),subject=1:8)
  d$A <- factor(ifelse(d$subject<=4,"a","b")); d$y <- seq_len(nrow(d)); d <- d[-1,]; d$y[1] <- NA
  x <- agri_design(y~A*time,d,"repeated",subject=subject,within=time)
  m <- agri_missing_report(x)
  expect_equal(m$n_rows,23); expect_equal(m$n_expected,24)
  expect_equal(m$n_missing,1); expect_equal(m$n_missing_total,2)
  expect_equal(sum(m$by_cell$n_missing),1)
  expect_equal(agri_table(m,format="data.frame")$n_missing_total,2)
  expect_equal(nrow(x$data),23)
  bad <- d; bad$y[1] <- Inf
  expect_false(agri_design(y~A*time,bad,"repeated",subject=subject,within=time)$validation$ok)
})
test_that("incomplete blocked permutation and ART cannot silently discard missing responses", {
  d <- expand.grid(A=1:2,B=1:2,block=1:4); d$y <- seq_len(nrow(d)); d$y[1] <- NA
  x <- agri_design(y~A*B,d,"factorial",block=block)
  expect_error(agri_rank(x,method="ART"),"missing response")
  expect_error(agri_rank(x,method="permuco"),"missing responses")
})
test_that("complete-subject sensitivity reports unavailable comparator explicitly", {
  d <- expand.grid(time=factor(1:3),subject=1:12)
  d$A <- factor(ifelse(d$subject<=6,"a","b")); d$y <- sin(seq_len(nrow(d)))
  d <- d[!(d$subject<=6 & as.integer(d$time)==(d$subject-1)%%3+1),]
  x <- agri_design(y~A*time,d,"repeated",subject=subject,within=time)
  s <- suppressWarnings(agri_missing_sensitivity(x,B=19,seed=4))
  expect_identical(s$status,"complete_subject_comparator_unavailable")
  expect_null(s$complete_subjects); expect_null(s$comparison)
  expect_s3_class(s$all_available,"agri_incomplete_wild")
})

test_that("subject namespace is consistent in a within-only design", {
  d <- expand.grid(time=factor(1:3),subject=1:6); d$y <- sin(seq_len(nrow(d))); d <- d[-1,]
  x <- agri_design(y~time,d,"repeated",subject=subject,within=time)
  m <- agri_missing_report(x); M <- m$repeated$observation_matrix
  ids <- rownames(M)[rowSums(M)==ncol(M)]
  expect_equal(sum(as.character(agriRank:::.subject_namespace(d,x)) %in% ids),15)
})
