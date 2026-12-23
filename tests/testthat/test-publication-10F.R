test_that("decision maps preserve the evaluated support and ties", {
 d <- data.frame(N=c(0,1,0),P=c(0,0,1),utility=c(2,3,3),point_optimal=c(FALSE,TRUE,TRUE))
 g <- agri_decision_plot(d,c("N","P")); expect_s3_class(g,"ggplot")
 expect_equal(nrow(g$data),3L); expect_equal(sum(g$data$.decision=="Point optimum"),2L)
 expect_error(agri_decision_plot(rbind(d,d),c("N","P")),"Duplicate")
 d2 <- data.frame(dose=1:3,utility=1:3,lower=0:2,upper=2:4,candidate=c(FALSE,TRUE,TRUE))
 expect_error(agri_decision_plot(d2,"dose"),"interval description")
 expect_s3_class(agri_decision_plot(d2,"dose",interval_label="Illustrative"),"ggplot")
})
