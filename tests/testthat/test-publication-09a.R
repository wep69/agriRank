test_that("editorial formatting preserves numeric values and p-value semantics", {
  d <- data.frame(estimate=c(1.23456,NA,Inf),p_value=c(.0004,0,NA),n=c(2L,3L,4L))
  x <- agri_publication_table(d,decimal_mark=",")
  expect_identical(x$raw,d)
  expect_identical(x$display$p_value,c("<0,001","0 (reported)","NA"))
  expect_identical(x$display$n,c("2","3","4"))
  expect_error(agri_publication_table(data.frame(p_value=2)),"Invalid p-value")
})
test_that("descriptives count rows and units separately, including empty responses", {
  d <- data.frame(trt=c("A","A","B","C"),id=c(1,1,2,3),y=c(1,3,NA,Inf))
  x <- agri_descriptive_table(d,"y","trt","id","kg")$raw
  expect_equal(x$n_rows,c(2,1,1)); expect_equal(x$n_units_observed,c(1,0,0))
  expect_equal(x$median,c(2,NA,NA)); expect_equal(x$n_nonfinite,c(0,1,1))
  expect_error(agri_descriptive_table(transform(d,trt=NA),"y","trt"),"Missing grouping")
})
