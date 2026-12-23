test_that("nested field adapters guard supported randomization layouts", {
  d <- expand.grid(block=factor(1:4),A=factor(1:2),B=factor(1:3),C=factor(1:2))
  d$y <- seq_len(nrow(d))
  x <- agri_design(y~A*B*C,d,"split_split",block=block,whole_plot=A,subplot=B,subsubplot=C)
  expect_true(x$validation$ok)
  expect_error(agri_rank(x,method="permuco"),"not admissible")
  expect_error(agri_rank(x,method="friedman"),"not admissible")
  for (bad in list(d[-1,],rbind(d,d[1,]))) {
    z <- agri_design(y~A*B*C,bad,"split_split",block=block,whole_plot=A,subplot=B,subsubplot=C)
    expect_false(z$validation$ok)
    expect_error(agri_rank(z),"exactly one row")
  }
  d$y[1] <- NA
  z <- agri_design(y~A*B*C,d,"split_split",block=block,whole_plot=A,subplot=B,subsubplot=C)
  expect_error(agri_rank(z,method="ART"),"Missing responses")
})

test_that("split plots and perpendicular strips reject duplicated intersections", {
  d <- expand.grid(block=factor(1:3),A=factor(1:2),B=factor(1:3)); d$y <- seq_len(nrow(d))
  expect_true(agri_design(y~A*B,d,"split_plot",block=block,whole_plot=A,subplot=B)$validation$ok)
  expect_true(agri_design(y~A*B,d,"strip_plot",block=block,strip_a=A,strip_b=B)$validation$ok)
  z <- agri_design(y~A*B,rbind(d,d[1,]),"strip_plot",block=block,strip_a=A,strip_b=B)
  expect_false(z$validation$ok)
})
