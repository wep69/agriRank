# Rscript audit/13C/validate_local.R PACKAGE_ROOT OUTPUT_DIR [--install-deps] [--extended]
a <- commandArgs(TRUE); if(length(a)<2L) stop("Supply source root and a new external output directory.")
root <- normalizePath(a[1],mustWork=TRUE); out <- normalizePath(a[2],mustWork=FALSE)
if(!file.exists(file.path(root,"DESCRIPTION"))) stop("Not a package root")
if(dir.exists(out)&&length(list.files(out,all.files=TRUE,no..=TRUE))) stop("Choose a new output directory")
dir.create(out,recursive=TRUE,showWarnings=FALSE);out<-normalizePath(out,mustWork=TRUE)
if(startsWith(paste0(out,"/"),paste0(root,"/"))) stop("Output must be outside source tree")
ver <- read.dcf(file.path(root,"DESCRIPTION"))[1,"Version"]
if(getRversion()<"4.1.0") stop("R >= 4.1.0 required")
lib <- file.path(out,"library");dir.create(lib);.libPaths(c(lib,.libPaths()))
# Package is installed in a fresh library; existing dependency libraries remain visible.
Sys.setenv(R_LIBS_USER=lib,R_LIBS=paste(.libPaths(),collapse=.Platform$path.sep),`_R_CHECK_FORCE_SUGGESTS_`="true",AGRIRANK_RUN_VIGNETTES="1")
exe <- function(name) file.path(R.home("bin"),paste0(name,if(.Platform$OS.type=="windows") ".exe" else ""))
R <- exe("R");RS <- exe("Rscript"); rows <- list(); ledger <- file.path(out,"ledger.csv")
record <- function(id,status,code,log) {rows[[length(rows)+1L]]<<-data.frame(stage=id,status=status,exit_code=code,log=log,stringsAsFactors=FALSE);write.csv(do.call(rbind,rows),ledger,row.names=FALSE)}
run <- function(id,exe,args) {log<-file.path(out,paste0(id,".log"));cat("Running ",id,"\n",sep="");code<-tryCatch(system2(exe,shQuote(args),stdout=log,stderr=log),error=function(e){cat(conditionMessage(e),file=log,append=TRUE);127L});record(id,if(identical(as.integer(code),0L))"pass" else "fail",code,log);identical(as.integer(code),0L)}
finish <- function(code) {writeLines(capture.output(sessionInfo()),file.path(out,"sessionInfo.txt"));quit(status=code)}
setwd(out)
if(!run("dependencies",RS,c(file.path(root,"audit/13A/dependencies.R"),root,file.path(out,"dependencies.csv"),if("--install-deps"%in%a)"--install"))) finish(1L)
if(!run("build",R,c("CMD","build",root)))finish(1L)
tarball<-file.path(out,paste0("agriRank_",ver,".tar.gz"));if(!file.exists(tarball)){record("tarball","fail",1L,tarball);finish(1L)}
if(!run("install",R,c("CMD","INSTALL",paste0("--library=",lib),tarball)))finish(1L)
api_ok<-run("installed-api",RS,c(file.path(root,"audit/12E/check_installed.R"),root))
check_ok<-run("check",R,c("CMD","check","--as-cran",tarball))
log<-file.path(out,"agriRank.Rcheck","00check.log");lines<-if(file.exists(log))readLines(log,warn=FALSE) else character(); status<-grep("^Status:",lines,value=TRUE)
# No warning/error or unexplained note can be silently accepted.
clean<-check_ok && (length(status)==1L && identical(trimws(status),"Status: OK"))
record("check-status",if(clean)"pass" else "review_or_fail",if(clean)0L else 1L,log)
if("--extended"%in%a){
 oracle<-file.path(out,"oracle");dir.create(oracle);file.copy(list.files(file.path(root,"audit/12A"),pattern="[.]csv$",full.names=TRUE),oracle)
 run("oracle",RS,c(file.path(root,"audit/12A/check.R"),oracle))
 run("benchmark",RS,c(file.path(root,"audit/12D/benchmark.R"),file.path(out,"benchmarks")))
 run("visual",RS,c(file.path(root,"audit/12F/visual_check.R"),file.path(out,"visual")))
} else record("extended","not_run",NA_integer_,"")
# Full scientific calibration, example review and visual approval are separate release gates.
record("release-gate","pending_manual_and_scientific_review",NA_integer_,"")
finish(if(api_ok&&clean&&!any(do.call(rbind,rows)$status=="fail"))0L else 1L)
