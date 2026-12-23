# Run from extracted package root with installed dependencies.
stopifnot(file.exists("DESCRIPTION"), requireNamespace("pkgload", quietly = TRUE),
          requireNamespace("testthat", quietly = TRUE))
pkgload::load_all(".")
files <- c("test-phase-01d.R", "test-bootstrap-hardening-0141.R",
           "test-author-report-0141.R", "test-api-contract-01b.R")
for (f in files) testthat::test_file(file.path("tests/testthat", f), stop_on_failure = TRUE)
testthat::test_local(".", stop_on_failure = TRUE)
