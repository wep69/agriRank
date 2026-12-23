test_that("bootstrap plots report stored outcomes", {
 d <- data.frame(replicate=1:4,status=c("valid","valid","fit","target"),warnings=c("","warning","",""))
 expect_s3_class(agri_bootstrap_plot(d),"ggplot")
 g <- agri_bootstrap_plot(d,"sequence"); expect_equal(sum(g$data$.warning),1L)
 expect_error(agri_bootstrap_plot(rbind(d,d)),"Invalid")
 h <- agri_bootstrap_plot(c(1,2,3,NA),"distribution",target="response")
 expect_equal(nrow(h$data),3L); expect_match(h$labels$caption,"3 of 4")
 expect_error(agri_bootstrap_plot(c(1,NA),"distribution",target="response"),"two finite")
})
