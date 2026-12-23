test_that("explicit factor is conditioned on all remaining factors", {
  d <- expand.grid(A=factor(c("a","b")),B=factor(c("x","y")),C=factor(c("i","j")),rep=1:4)
  d$y <- as.numeric(d$A)+as.numeric(d$B)+d$rep
  f <- structure(list(design=agri_design(y~A*B*C,d,"factorial"),response="y",method="kruskal",estimand="relative_effect"),class="agri_rank_fit")
  a <- agri_pairs(f,factor="A")
  expect_equal(nrow(a),4L); expect_setequal(unique(c(a$group1,a$group2)),levels(d$A))
  expect_error(agri_pairs(f,by="A",factor="A"),"conditioning factor")
})
test_that("blocked comparisons never fall back to independent tests", {
  d <- expand.grid(g=factor(c("a","b")),block=factor(1:5)); d$y <- seq_len(nrow(d))
  f <- np_rcbd(y~g,d,block,method="friedman")
  a <- agri_pairs(f); dif <- d$y[d$g=="a"]-d$y[d$g=="b"]
  walsh <- outer(dif,dif,"+")/2
  expect_equal(a$hodges_lehmann,median(walsh[upper.tri(walsh,diag=TRUE)]))
  f$design$data <- rbind(d,d[1,]); b <- suppressWarnings(agri_pairs(f))
  expect_true(all(b$paired_by_block)); expect_true(all(is.na(b$p_value)))
})
test_that("generic contrast matrix is validated and column names are respected", {
  d <- data.frame(g=factor(rep(c("a","b"),each=5)),y=c(1,3,4,6,7,2,4,5,8,10))
  f <- np_crd(y~g,d)
  C <- matrix(c(1,-1),1,dimnames=list("a-b",c("a","b")))
  a <- suppressWarnings(agri_contrast(f,C,B=49,seed=5))
  b <- suppressWarnings(agri_contrast(f,C[,2:1,drop=FALSE],B=49,seed=5))
  expect_equal(a,b); expect_equal(a$estimate,diff(rev(agri_effects(f)$relative_effect)))
  expect_error(agri_contrast(f,matrix(c(1,1),1)),"sum to zero")
  expect_error(agri_contrast(f,matrix(c(NA,1),1)),"finite numeric")
})
