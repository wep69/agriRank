a<-commandArgs(TRUE); out<-if(length(a)) a[1] else "results-02E";dir.create(out,recursive=TRUE,showWarnings=FALSE)
for(p in c("agriRank","quantreg","mgcv","drc")) if(!requireNamespace(p,quietly=TRUE)) stop("Missing ",p)
writeLines(capture.output(sessionInfo()),file.path(out,"sessionInfo.txt"));set.seed(581)
d<-data.frame(dose=rep(seq(0,15),each=10));d$y<-20+4*pmin(d$dose,10)-.2*pmin(d$dose,10)^2+rnorm(nrow(d),sd=.6)
d$w<-rep(c(1,2),length.out=nrow(d));q<-agriRank::agri_np_regression(y~dose,d,method="quantile",tau=.5,weights=d$w);ref<-quantreg::rq(y~dose,d,tau=.5,weights=w)
g<-data.frame(dose=0:15);p<-as.numeric(agriRank::agri_np_predict(q,g));r<-as.numeric(predict(ref,g));stopifnot(isTRUE(all.equal(p,r,tolerance=1e-6)))
f<-agriRank::agri_np_regression(y~dose,d,method="gam",k=8); pp<-as.numeric(agriRank::agri_np_predict(f,g)); truth<-20+4*pmin(g$dose,10)-.2*pmin(g$dose,10)^2
utils::write.csv(data.frame(dose=g$dose,truth=truth,gam=pp,quantile=p,quantreg=r),file.path(out,"curve.csv"),row.names=FALSE)
# Capture current CV behavior, not a passing assertion for the known weight bug.
cv<-try(agriRank::agri_np_compare(y~dose,d,methods="quantile",weights=d$w,kfold=5),silent=TRUE)
saveRDS(cv,file.path(out,"weighted_cv_current.rds"))
# External reference for a parametric Emax-type model, not an agriRank implementation.
e<-data.frame(dose=rep(c(.5,1,2,4,8,16,32),each=12));e$y<-10+30*e$dose/(4+e$dose)+rnorm(nrow(e),sd=.25)
fit<-drc::drm(y~dose,data=e,fct=drc::LL.4());ed<-drc::ED(fit,50,interval="delta",display=FALSE)
saveRDS(list(ed50=ed,fit=fit,gam_rmse=sqrt(mean((pp-truth)^2))),file.path(out,"reference.rds"));writeLines("Quantile reference checked; future adapters and CV coverage not certified.",file.path(out,"completed.txt"))
