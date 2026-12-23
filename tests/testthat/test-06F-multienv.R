test_that("multi-environment effects give equal weight to environments", {
 d <- expand.grid(env=1:3,block=1:4,trt=c("A","B")); d$y <- d$block+ifelse(d$trt=="A",0,1)
 a <- agri_multienv_bootstrap(d,"y","env","block","trt",B=29,keep_replicates=TRUE)
 b <- agri_multienv_bootstrap(d,"y","env","block","trt",scope="population",B=29,keep_replicates=TRUE)
 expect_equal(a$table$estimate,b$table$estimate); expect_equal(colMeans(b$replicates),rep(.5,29))
 expect_equal(apply(b$replicates,1,sd),c(0,0),tolerance=1e-12)
 expect_error(agri_multienv_bootstrap(d[-1,],"y","env","block","trt",B=19),"Complete")
})
