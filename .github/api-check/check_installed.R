# Rscript .github/api-check/check_installed.R PACKAGE_ROOT
args <- commandArgs(TRUE); root <- normalizePath(if(length(args)) args[1L] else ".",mustWork=TRUE)
b <- read.csv(file.path(root,".github/api-check/api_baseline.csv"),stringsAsFactors=FALSE,na.strings=NULL)
ns <- loadNamespace("agriRank")
stopifnot(as.character(utils::packageVersion("agriRank"))==read.dcf(file.path(root,"DESCRIPTION"))[1,"Version"])
expected <- b$symbol[b$kind=="export"]
actual <- getNamespaceExports("agriRank")
stopifnot(all(expected %in% actual))
extra <- setdiff(actual,expected)
# LazyData may expose data objects; additions of functions must be reviewed.
if(length(extra)) stopifnot(!any(vapply(extra,function(n) is.function(getExportedValue("agriRank",n)),logical(1))))
for(i in seq_len(nrow(b))) {
 r <- b[i,]; f <- get(r$symbol,envir=ns,inherits=FALSE)
 ref <- eval(parse(text=paste0("function",r$signature," NULL"),keep.source=FALSE),envir=ns)
 if(!is.function(f)||!identical(formals(f),formals(ref))) stop("Formals changed: ",r$symbol)
 if(r$kind=="S3") {
  gen <- if(r$generic=="plot") asNamespace("graphics") else if(exists(r$generic,asNamespace("stats"),inherits=FALSE)) asNamespace("stats") else baseenv()
  dispatched <- utils::getS3method(r$generic,r$s3_class,optional=TRUE,envir=gen)
  if(is.null(dispatched)||!identical(dispatched,f)) stop("S3 dispatch mismatch: ",r$symbol)
 }
}
cat("Installed API and S3 dispatch passed.\n");print(sessionInfo())
