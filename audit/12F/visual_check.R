# Rscript audit/12F/visual_check.R OUTPUT_DIR
library(agriRank)
a <- commandArgs(TRUE); out <- if(length(a)) a[1] else "visual-results"
if(dir.exists(out)&&length(list.files(out,all.files=TRUE,no..=TRUE))) stop("Choose empty visual output directory")
dir.create(out,recursive=TRUE,showWarnings=FALSE)
rows <- list()
run <- function(id,fun) {
 warnings <- character(); msg <- ""; status <- "pass"
 tryCatch(withCallingHandlers(fun(),warning=function(w){warnings<<-c(warnings,conditionMessage(w));invokeRestart("muffleWarning")}),error=function(e){status<<-"fail";msg<<-conditionMessage(e)})
 if(length(warnings)&&status=="pass") status <- "review_warning"
 rows[[length(rows)+1L]] <<- data.frame(id,status,message=msg,warnings=paste(warnings,collapse=" | "))
}
t <- expand.grid(A=c("Cultivar 1","Cultivar 2"),B=c("Dry","Irrigated"),C=c("N1","N2"),stringsAsFactors=FALSE)
t$cell <- as.character(seq_len(nrow(t)));t$median <- seq_len(nrow(t));t$q1 <- t$median-.2;t$q3 <- t$median+.2
t$letter_1 <- "a";t$letter_2 <- "A";t$letter_3 <- "\u03b1";t$letters_combined <- "a | A | \u03b1"
x <- structure(list(table=t,observed=data.frame(cell=t$cell,value=t$median),factors=c("A","B","C"),response="Yield",caption="Synthetic editorial fixture; letters are not statistical results."),class="agri_factorial_cld")
# Explicit synthetic editorial fixture, not an inferential result.
for(ext in c("pdf","svg","png","tiff")) local({ e <- ext;run(paste0("factorial_",e),function(){p<-agri_factorial_plot(x,letters="all",response_unit="kg/ha");stopifnot(identical(p$data$.lab,t$letters_combined));f<-agri_save_plot(p,file.path(out,paste0("factorial.",e)),width=180,height=120,dpi=300);stopifnot(all(file.exists(f)),all(file.info(f)$size>0))})})
for(ext in c("csv","html","tex","docx","xlsx")) local({e<-ext;run(paste0("table_",e),function(){d<-data.frame(cultivar=c("A & B","<C>"),letters=c("a A \u03b1","b B \u03b2"),p_value=c(.00001,.2),estimate=c(1.234567,2.345678));obj<-agri_publication_table(d,caption="Synthetic editorial fixture",notes="Conditional alphabets; not equivalence.");f<-agri_export_table(obj,file.path(out,paste0("table-",e,".",e)));stopifnot(all(file.exists(f)),identical(readRDS(f["object"]),obj))})})
run("distribution",function(){p<-agri_distribution_plot(iris,"Sepal.Length","Species");agri_save_plot(p,file.path(out,"distribution.png"),width=180,height=120,dpi=300)})
write.csv(do.call(rbind,rows),file.path(out,"visual-ledger.csv"),row.names=FALSE)
writeLines(capture.output(sessionInfo()),file.path(out,"sessionInfo.txt"))
if(any(do.call(rbind,rows)$status!="pass")) quit(status=1)
