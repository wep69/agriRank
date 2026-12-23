test_that("isotonic fit pools tied doses independently of row order", {
 d <- data.frame(x=c(1,1,2,2,3,3),y=c(5,1,1,3,6,8))
 f <- agri_np_regression(y~x,d,method="isotonic",shape="increasing")
 z <- agri_np_regression(y~x,d[c(2,1,4,3,6,5),],method="isotonic",shape="increasing")
 expect_equal(as.numeric(agri_np_predict(f,data.frame(x=1:3))),c(2.5,2.5,7))
 expect_equal(agri_np_predict(f,data.frame(x=1:3)),agri_np_predict(z,data.frame(x=1:3)))
})
