test_that("time-to-event bootstrap preserves complete units and censoring", {
 d <- data.frame(u=rep(1:3,each=3),s=rep(c(0,2,4),3),e=rep(c(2,4,Inf),3),n=c(2,3,1,1,4,1,2,2,2))
 z <- agri_tte_bootstrap(d,"n","s","e","u",B=29,keep_replicates=TRUE)
 expect_equal(z$table$estimate,c(5,14)/18)
 expect_true(all(z$replicates[2,]>=z$replicates[1,]))
 expect_error(agri_tte_bootstrap(d[-3,],"n","s","e","u",B=9),"schedule")
})
