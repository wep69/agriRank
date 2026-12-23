# Run from package root: Rscript audit/01B/check_api.R
# Checks signatures on the loaded namespace; never executes statistical methods here.
stopifnot(requireNamespace("pkgload", quietly = TRUE))
base <- read.csv("audit/01B/formals_baseline.csv", check.names = FALSE,
                 stringsAsFactors = FALSE, na.strings = NULL)
invisible(lapply(list.files("R", pattern = "[.]R$", full.names = TRUE), parse))
pkgload::load_all(".", export_all = FALSE)
ns <- asNamespace("agriRank")
expected_exports <- base$symbol[base$kind == "export"]
stopifnot(setequal(getNamespaceExports("agriRank"), expected_exports))
for (i in seq_len(nrow(base))) {
  row <- base[i, ]
  f <- if (row$kind == "export") getExportedValue("agriRank", row$symbol) else
    get(row$symbol, envir = ns, inherits = FALSE)
  expected <- eval(parse(text = paste0("function", row$signature, " NULL"), keep.source = FALSE), envir = ns)
  if (!is.function(f) || !identical(formals(f), formals(expected)))
    stop("Changed formals: ", row$symbol)
}
# Actual S3 dispatch, rather than merely checking that an implementation exists.
for (i in which(base$kind == "S3")) {
  row <- base[i, ]
  generic_env <- if (exists(row$generic, envir = asNamespace("stats"), inherits = FALSE))
    asNamespace("stats") else baseenv()
  f <- utils::getS3method(row$generic, row$s3_class, optional = TRUE, envir = generic_env)
  if (is.null(f) || !identical(f, get(row$symbol, envir = ns, inherits = FALSE)))
    stop("S3 registration/dispatch mismatch: ", row$symbol)
}
cat("Public signatures and registered S3 dispatch checked.\n")
print(sessionInfo())
