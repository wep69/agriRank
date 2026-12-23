test_that("advanced intervals require appropriate auxiliary quantities", {
  x <- c(2,4,5,7,8,10,13,16); set.seed(42)
  b <- replicate(1999,{z <- sample(x,replace=TRUE); c(mean(z),sd(z)/sqrt(length(z)))})
  j <- matrix(vapply(seq_along(x),function(i) mean(x[-i]),numeric(1)),nrow=1)
  d <- b[1,,drop=FALSE]; s <- b[2,,drop=FALSE]; p <- mean(x)
  a <- agri_boot_interval(p,d,method="bca",jackknife=j)
  expect_true(a$lower<a$upper)
  expect_true(is.finite(a$acceleration))
  se <- sd(x)/sqrt(length(x))
  st <- agri_boot_interval(p,d,method="studentized",se=se,replicate_se=s)
  ok <- as.numeric(s)>0
  q <- quantile((as.numeric(d)[ok]-p)/as.numeric(s)[ok],c(.025,.975),names=FALSE)
  expect_equal(c(st$lower,st$upper),p-se*rev(q))
  expect_error(agri_boot_interval(p,d,method="bca"),"delete-one")
  expect_error(agri_boot_interval(p,d,method="bca",jackknife=matrix(1,1,8)),"degenerate")
  expect_error(agri_boot_interval(p,d,method="studentized",se=0,replicate_se=s),"positive")
  s[1,1] <- 0
  z <- suppressWarnings(agri_boot_interval(p,d,method="studentized",se=se,replicate_se=s))
  expect_false(1 %in% attr(z,"valid_replicates"))
})
test_that("classical public intervals match internal calculations", {
  d <- matrix(seq_len(1000),nrow=1); p <- 500
  for (m in c("percentile","basic","normal")) {
    r <- agri_boot_interval(p,d,method=m)
    e <- agriRank:::.agri_boot_ci(p,d,method=m)
    expect_equal(c(r$lower,r$upper),c(e$lower,e$upper))
  }
})
