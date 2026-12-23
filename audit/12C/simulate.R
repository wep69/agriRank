# Rscript audit/12C/simulate.R output_dir 2000 1999
library(agriRank)
a <- commandArgs(TRUE);out <- if(length(a)) a[1] else "results-12C"; M <- if(length(a)>1) as.integer(a[2]) else 2000L; B <- if(length(a)>2) as.integer(a[3]) else 1999L
stopifnot(M>=2,B>=2);dir.create(out,showWarnings=FALSE,recursive=TRUE)
sc <- expand.grid(n=c(10,30),delta=c(0,.5,1),shape=c("normal","lognormal","discrete"),ratio=c(1,2),stringsAsFactors=FALSE)
# Same latent normal shifts; lognormal monotone transform preserves superiority; discrete exact probability via binning.
truth <- function(delta,shape) {if(shape!="discrete") return(pnorm(delta/sqrt(2))-.5);k <- -12:12;pa <- pnorm(k+.5-delta)-pnorm(k-.5-delta);pb <- pnorm(k+.5)-pnorm(k-.5);sum(outer(pa,pb)*((outer(k,k,">"))+.5*outer(k,k,"==")))-.5}
rows <- list();for(s in seq_len(nrow(sc))) {
 z <- sc[s,];target <- truth(z$delta,z$shape)
 for(i in seq_len(M)) {set.seed(120300+s*100000+i);n <- z$n;x <- rnorm(n,z$delta);y <- rnorm(n*z$ratio);if(z$shape=="lognormal") {x<-exp(x);y<-exp(y)};if(z$shape=="discrete") {x<-round(x);y<-round(y)}
 d<-data.frame(g=factor(rep(c("A","B"),c(length(x),length(y)))),y=c(x,y));status<-"ok";msg<-"";warnings<-character();r<-tryCatch(withCallingHandlers({f<-agri_rank(agri_design(y~g,d,"crd"),method="kruskal");agri_effect_bootstrap(f,C=matrix(c(1,-1),1),estimand="unweighted",B=B,seed=i,method="simultaneous")},warning=function(w){warnings<<-c(warnings,conditionMessage(w));invokeRestart("muffleWarning")}),error=function(e){status<<-"fail";msg<<-conditionMessage(e);NULL});
 rows[[length(rows)+1L]]<-data.frame(scenario=s,rep=i,status,truth=target,lower=if(is.null(r)) NA else r$lower,upper=if(is.null(r)) NA else r$upper,p_adjusted=if(is.null(r)) NA else r$p_adjusted,B_valid=if(is.null(r)) NA else r$B_valid,error=msg,warnings=paste(warnings,collapse=" | "))}
 # checkpoint to retain failure evidence
 write.csv(do.call(rbind,rows),file.path(out,"replications.csv"),row.names=FALSE)
}
d<-do.call(rbind,rows);summary<-do.call(rbind,lapply(split(d,d$scenario),function(r){ok<-r$status=="ok" & is.finite(r$lower)&is.finite(r$upper)&is.finite(r$p_adjusted);n<-sum(ok);cov<-if(n) mean(r$lower[ok]<=r$truth[ok]&r$upper[ok]>=r$truth[ok]) else NA;rej<-if(n) mean(r$p_adjusted[ok]<.05) else NA;data.frame(scenario=r$scenario[1],M=nrow(r),valid=n,coverage=cov,coverage_mcse=sqrt(cov*(1-cov)/n),rejection=rej,rejection_mcse=sqrt(rej*(1-rej)/n))}));write.csv(cbind(sc,summary[match(seq_len(nrow(sc)),summary$scenario),]),file.path(out,"summary.csv"),row.names=FALSE);writeLines(capture.output(sessionInfo()),file.path(out,"sessionInfo.txt"))
if(any(summary$valid<.95*M)) quit(status=1)
