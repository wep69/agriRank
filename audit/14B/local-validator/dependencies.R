# Rscript audit/13A/dependencies.R [root] [output] [--install]
a <- commandArgs(TRUE); root <- normalizePath(if(length(a)) a[1] else ".",mustWork=TRUE); out <- if(length(a)>1) a[2] else "dependencies.csv"
d <- read.dcf(file.path(root,"DESCRIPTION")); spec <- unlist(strsplit(paste(d[1,c("Depends","Imports","Suggests")],collapse=","),",",fixed=TRUE)); spec <- trimws(spec); spec <- spec[nzchar(spec)]
names <- trimws(sub("\\s*\\(.*$","",spec)); keep <- names!="R"; spec <- spec[keep]; names <- names[keep]
# Audit-only dependencies are not runtime Imports.
extra <- c("boot","rcmdcheck","pkgload","svglite","ragg"); spec <- c(spec,extra[!extra%in%names]);names <- c(names,extra[!extra%in%names])
if("--install"%in%a) {
  missing <- vapply(seq_along(names),function(i) {
    n <- names[i]; if(!requireNamespace(n,quietly=TRUE)) return(TRUE)
    if(!grepl("\\(",spec[i])) return(FALSE)
    z <- regmatches(spec[i],regexec("\\((>=|<=|==|>|<)\\s*([^ )]+)\\)",spec[i]))[[1]]
    length(z)!=3L || !do.call(z[2],list(utils::packageVersion(n),package_version(z[3])))
  },logical(1))
  if(any(missing)) install.packages(names[missing],lib=.libPaths()[1],repos="https://cloud.r-project.org",dependencies=NA)
}
rows <- lapply(seq_along(names),function(i){n<-names[i];ok<-requireNamespace(n,quietly=TRUE);v<-if(ok)as.character(utils::packageVersion(n)) else NA_character_;status<-if(ok)"available" else "missing"; if(ok&&grepl("\\(",spec[i])) {m<-regexec("\\((>=|<=|==|>|<)\\s*([^ )]+)\\)",spec[i]);z<-regmatches(spec[i],m)[[1]];if(length(z)!=3L||!do.call(z[2],list(package_version(v),package_version(z[3]))))status<-"incompatible"}; data.frame(package=n,requirement=spec[i],version=v,status=status)})
result <- do.call(rbind,rows);write.csv(result,out,row.names=FALSE);print(result);if(any(result$status!="available"))quit(status=1)
