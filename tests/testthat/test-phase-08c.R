
test_that("three alphabets correspond to the conditional decisions", {
  skip_if_not_installed("multcompView")
  d <- expand.grid(A=factor(c("a","b")),B=factor(c("x","y")),C=factor(c("i","j")),r=1:8)
  set.seed(82); d$y <- rnorm(nrow(d))+as.numeric(d$A)*as.numeric(d$C)
  f <- structure(list(design=agri_design(y~A*B*C,d,"factorial"),response="y",method="rankFD",estimand="relative_effect"),class="agri_rank_fit")
  z <- agri_factorial_cld(f,scope="direction"); expect_equal(nrow(z$table),8L)
  expect_equal(length(unique(z$comparisons$adjustment_family)),3L)
  expect_true(all(utf8ToInt(paste0(z$table$letter_3,collapse="")) %in% c(32,48:57,945:961,963:969)))
  expect_equal(length(unique(.cld_symbols(100L,3L))),100L)
  for(k in seq_along(z$factors)) {
    v <- z$factors[k]; st <- as.character(.interaction_key(z$table,setdiff(z$factors,v)))
    q <- z$comparisons[z$comparisons$comparison_factor==v,]
    for(i in seq_len(nrow(q))) {
      a <- which(st==q$stratum[i]&z$table[[v]]==q$group1[i]); b <- which(st==q$stratum[i]&z$table[[v]]==q$group2[i])
      expect_equal(length(a),1L); expect_equal(length(b),1L)
      la <- strsplit(z$table[[paste0("letter_",k)]][a]," ")[[1]]
      lb <- strsplit(z$table[[paste0("letter_",k)]][b]," ")[[1]]
      expect_equal(length(intersect(la,lb))>0,q$p_adjusted[i]>=z$alpha)
    }
  }
})
