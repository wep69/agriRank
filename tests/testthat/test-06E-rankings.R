test_that("ranking bootstrap keeps blocks and splits first-place ties", {
 d <- expand.grid(block=1:8,item=c("A","B","C")); d$y <- ifelse(d$item=="C",0,1)
 x <- agri_rankings(y~item,d,block="block",worth=FALSE)
 a <- agri_rankings_bootstrap(x,B=29)
 expect_equal(sum(a$stability$first_share),1)
 expect_equal(a$stability$first_share[match(c("A","B"),a$stability$item)],c(.5,.5))
 x2 <- agri_rankings(y~item,d[-1,],block="block",worth=FALSE)
 expect_null(agri_rankings_bootstrap(x2,B=29)$stability)
})
