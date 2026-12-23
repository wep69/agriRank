# Run with Rscript after installing the corresponding source snapshot.
a <- commandArgs(TRUE); out <- if(length(a)) a[1] else "results-02D"; dir.create(out,recursive=TRUE,showWarnings=FALSE)
for(p in c("agriRank","boot","quantreg")) if(!requireNamespace(p,quietly=TRUE)) stop("Missing ",p)
writeLines(capture.output(sessionInfo()),file.path(out,"sessionInfo.txt"))
set.seed(241); d <- data.frame(x=rep(1:12,each=5)); d$y <- 3+2*d$x+rnorm(nrow(d))
f <- agriRank::agri_np_regression(y~x,d,method="quantile",tau=.5)
g <- data.frame(x=3:9); ans <- lapply(c("percentile","basic","normal"),function(m) agriRank::agri_np_bootstrap(f,newdata=g,B=999,seed=19,ci_method=m,keep_replicates=TRUE,min_valid=.8))
r <- attr(ans[[1]],"replicates"); keep <- apply(r,2,function(v) all(is.finite(v))); r <- r[,keep,drop=FALSE]; t0 <- ans[[1]]$fit
stopifnot(sum(keep)==attr(ans[[1]],"successful"),nrow(attr(ans[[1]],"diagnostics"))==999)
q <- apply(r,1,quantile,probs=c(.025,.975),names=FALSE); se <- apply(r,1,sd); c0 <- 2*t0-rowMeans(r)
close <- function(x,y) isTRUE(all.equal(as.numeric(x),as.numeric(y),tolerance=1e-8))
stopifnot(close(ans[[1]]$lower,q[1,]),close(ans[[2]]$lower,2*t0-q[2,]),close(ans[[2]]$upper,2*t0-q[1,]),close(ans[[3]]$lower,c0-qnorm(.975)*se),close(ans[[3]]$upper,c0+qnorm(.975)*se))
for(z in ans) stopifnot(identical(attr(z,"replicates"),attr(ans[[1]],"replicates")))
s <- agriRank::agri_np_bootstrap(f,newdata=g,B=999,seed=19,band="simultaneous",keep_replicates=TRUE,min_valid=.8)
stopifnot(all(se>0)); crit <- quantile(apply(abs(sweep(sweep(r,1,t0),1,se,"/")),2,max),.95,names=FALSE); stopifnot(close(s$lower,t0-crit*se),close(s$upper,t0+crit*se))
# Reference only: regular independent mean. No claim that these intervals validate nonregular targets.
set.seed(21); b <- boot::boot(d$y,function(y,i)c(mean(y[i]),var(y[i])/length(i)),R=1999)
ref <- boot::boot.ci(b,type=c("norm","basic","perc","bca","stud"),index=c(1,2))
saveRDS(list(pointwise=ans,simultaneous=s,boot_reference=ref),file.path(out,"intervals.rds")); writeLines("Algebra/ledger checks completed; coverage and cluster calibration still open.",file.path(out,"completed.txt"))
