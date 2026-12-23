library(agriRank)
a <- commandArgs(TRUE); path <- if(length(a)) a[1] else "audit/12A"
close <- function(x,y,tol=1e-10) stopifnot(isTRUE(all.equal(as.numeric(x),as.numeric(y),tolerance=tol)))
ref <- read.csv(file.path(path,"effect_oracle.csv")); groups <- list(c(1,2,2),c(2,3,4,4,5),c(1,5));e <- agriRank:::.rank_mixture_effects(groups); close(e$weighted,ref$weighted);close(e$unweighted,ref$unweighted)
r <- read.csv(file.path(path,"interval_oracle.csv"));for(i in seq_len(nrow(r))) {q <- agri_boot_interval(4,matrix(c(1,2,3,4,4,5,5,7,9),nrow=1),method=r$method[i]);close(q$lower,r$lower[i]);close(q$upper,r$upper[i])}
d <- read.csv(file.path(path,"plateau_oracle.csv")); f <- agri_np_plateau(y~x,d,model="quadratic_plateau");close(f$parameters$estimate,c(5,20,2),1e-5);close(predict(f,d$x),d$y,1e-5)
writeLines(capture.output(sessionInfo()),file.path(path,"sessionInfo-local.txt"))
