test_that("omnibus table keeps native columns and metadata", {
  d <- data.frame(effect="trt",statistic=3.123456,df=2,p_value=.01234,denominator_df=17.4)
  x <- structure(list(omnibus=d,method="rankFD",design=list(design="factorial"),estimand="relative_effect"),class="agri_rank_fit")
  z <- agri_omnibus_table(x)
  expect_identical(z$raw,d); expect_identical(z$metadata$context$estimand,"relative_effect")
  expect_identical(z$display$p_value,"0.012")
  expect_error(agri_omnibus_table(structure(list(),class="agri_rank_fit")),"No stored")
})
