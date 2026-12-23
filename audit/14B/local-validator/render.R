# Rscript audit/11F/validar_documentacao.R (package root)
args <- commandArgs(trailingOnly=TRUE)
root <- normalizePath(if(length(args)) args[1L] else ".", mustWork=TRUE)
out <- normalizePath(args[2], mustWork=FALSE)
dir.create(out,recursive=TRUE,showWarnings=FALSE)
out <- normalizePath(out,mustWork=TRUE)
setwd(root)
if (!file.exists("DESCRIPTION")) stop("Run from package root.")
need <- c("agriRank","knitr","rmarkdown")
if (!all(vapply(need,requireNamespace,logical(1),quietly=TRUE))) stop("Install package and documentation dependencies.")
if (as.character(utils::packageVersion("agriRank")) != read.dcf("DESCRIPTION")[1,"Version"]) stop("Installed version differs from source.")
if (!rmarkdown::pandoc_available()) stop("Pandoc unavailable.")
Sys.setenv(AGRIRANK_RUN_VIGNETTES="1")
scratch <- tempfile("agri-doc-");dir.create(scratch)
file.copy(list.files(file.path(root,"vignettes"),full.names=TRUE,all.files=TRUE,no..=TRUE),scratch,recursive=TRUE)

writeLines(capture.output(sessionInfo()),file.path(out,"sessionInfo.txt"))
ledger <- list()
for (src in list.files(scratch,pattern="[.]Rmd$",full.names=TRUE)) {
  for (ext in c("html","pdf")) {
    nm <- tools::file_path_sans_ext(basename(src)); status <- "pass"; msg <- ""; warnings <- character()
    zz <- file(file.path(out,paste0(nm,"-",ext,".log")),"wt"); sink(zz); sink(zz,type="message")
    tryCatch(withCallingHandlers({
      fmt <- if(ext=="html") rmarkdown::html_document(self_contained=TRUE) else rmarkdown::pdf_document(latex_engine="xelatex")
      rmarkdown::render(src,output_format=fmt,output_file=paste0(nm,".",ext),output_dir=out,envir=new.env(parent=globalenv()),quiet=FALSE)
      if(!file.exists(file.path(out,paste0(nm,".",ext)))) stop("Output missing")
    },warning=function(w) {warnings <<- c(warnings,conditionMessage(w))}),error=function(e) {status <<- "fail"; msg <<- conditionMessage(e); message(msg)},finally={sink(type="message");sink();close(zz)})
    ledger[[length(ledger)+1L]] <- data.frame(source=src,format=ext,status=status,error=msg,warnings=paste(warnings,collapse=" | "),stringsAsFactors=FALSE)
  }
}
result <- do.call(rbind,ledger)
write.csv(result,file.path(out,"render-ledger.csv"),row.names=FALSE,fileEncoding="UTF-8")
unlink(scratch,recursive=TRUE)
if(any(result$status!="pass")) quit(status=1)
# Review conditional chunks, optional dependencies, warnings and three distinct examples separately.
