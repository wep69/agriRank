test_that("subject bootstrap keeps entire trajectories and strata", {
 d <- expand.grid(subject=1:8,time=1:3); d$g <- ifelse(d$subject<=4,"A","B"); d$y <- d$subject+d$time
 a <- agri_repeated_bootstrap(d,"y","subject","time","g",B=29,keep_replicates=TRUE)
 expect_equal(nrow(a$table),6L); expect_equal(colMeans(a$replicates),rep(.5,29))
 expect_error(agri_repeated_bootstrap(d[-1,],"y","subject","time","g",B=19),"Complete")
 d$y[1] <- NA_real_; expect_error(agri_repeated_bootstrap(d,"y","subject","time","g",B=19),"Finite")
})
