test_that("multi-environment declarations distinguish observed environments and nested units", {
  d <- expand.grid(E=1:2,B=1:3,A=1:2); d$id <- seq_len(nrow(d)); d$y <- d$id
  x <- agri_design(y~A*E,d,"multienv",environment=E,block=B,id=id)
  expect_true(x$validation$ok)
  z <- design_summary(x)$environment_layout
  expect_equal(z$n_blocks,c(3L,3L)); expect_equal(z$n_treatment_cells,c(2L,2L))
  expect_error(agri_rank(x,spatial=list(x="row",y="col")),"Spatial dependence")
  expect_false(agri_design(y~A*E,d[d$E==1,],"multienv",environment=E,block=B)$validation$ok)
  expect_false(agri_design(y~A*E,rbind(d,d[1,]),"multienv",environment=E,block=B,id=id)$validation$ok)
  expect_false(agri_design(y~A*E,d,"multienv",environment=E,block=B,quantitative=E)$validation$ok)
})
