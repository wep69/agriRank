test_that("triple factorial contrasts use all directions and conditioning strata", {
 d <- expand.grid(A=c("a","b"),B=c("u","v"),C=c("x","y"),rep=1:8)
 d$y <- sin(seq_len(nrow(d)))+seq_len(nrow(d))/100
 f <- structure(list(design=agri_design(y~A*B*C,d,"factorial"),response="y",estimand="relative_effect"),class="agri_rank_fit")
 a <- suppressWarnings(agri_factorial_bootstrap(f,B=99,keep_replicates=TRUE))
 b <- suppressWarnings(agri_factorial_bootstrap(f,B=99,scope="direction",keep_replicates=TRUE))
 q <- suppressWarnings(agri_factorial_bootstrap(f,B=99,scope="stratum"))
 expect_equal(nrow(a),12L); expect_equal(length(unique(b$adjustment_family)),3L)
 expect_equal(length(unique(q$adjustment_family)),12L)
 expect_equal(attr(a,"replicates"),attr(b,"replicates"))
 expect_true(all(a$p_adjusted>=b$p_adjusted & b$p_adjusted>=q$p_adjusted))
 expect_equal(unname(rowSums(attr(a,"contrast_matrix"))),rep(0,12))
})
