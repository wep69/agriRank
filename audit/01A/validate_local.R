# Run from package root: Rscript audit/01A/validate_local.R
stopifnot(file.exists("DESCRIPTION"), requireNamespace("pkgload", quietly=TRUE), requireNamespace("testthat", quietly=TRUE))
base <- read.csv("audit/01A/public_api.csv", check.names=FALSE)
registry <- read.csv("audit/01A/s3_registry.csv", check.names=FALSE)
# Parse all source files first; execution and tests are separate gates.
invisible(lapply(list.files("R", pattern="[.]R$", full.names=TRUE), parse))
pkgload::load_all(".", export_all=FALSE)
ns <- asNamespace("agriRank")
for(i in seq_len(nrow(base))) {
  f <- getExportedValue("agriRank", base[["function"]][i])
  expected <- eval(parse(text=paste0("function", base$signature[i], " NULL")), envir=ns)
  stopifnot(is.function(f), identical(formals(f), formals(expected)))
}
for(n in registry$implementation) stopifnot(is.function(get(n, envir=ns, inherits=FALSE)))
print(sessionInfo())
testthat::test_local(".", stop_on_failure=TRUE)
cat("Local API and test suite completed; separate R CMD build/check and scientific calibration still required.\n")
