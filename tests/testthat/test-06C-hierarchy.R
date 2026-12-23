test_that("whole-block hierarchical bootstrap preserves complete treatment cells", {
 d <- expand.grid(block=1:6,A=1:2,B=1:2,C=1:2); d$y <- d$block+d$A+d$B+d$C
 a <- agri_hierarchy_bootstrap(d,"y","block",c("A","B","C"),B=29,keep_replicates=TRUE)
 expect_equal(nrow(a$table),8L); expect_equal(colMeans(a$replicates),rep(.5,29))
 expect_error(agri_hierarchy_bootstrap(d[-1,],"y","block",c("A","B","C"),B=19),"Complete")
 expect_equal(a$replicates,agri_hierarchy_bootstrap(d,"y","block",c("A","B","C"),B=29,keep_replicates=TRUE)$replicates)
})
