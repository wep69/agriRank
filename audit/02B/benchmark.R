# Run after installing the corresponding snapshot and optional packages.
args <- commandArgs(trailingOnly=TRUE)
out <- if(length(args)) args[1] else "results-02B"
dir.create(out,recursive=TRUE,showWarnings=FALSE)
required <- c("agriRank","coin","ARTool","permuco")
missing <- required[!vapply(required,requireNamespace,logical(1),quietly=TRUE)]
if(length(missing)) stop("Missing packages: ",paste(missing,collapse=", "))
writeLines(capture.output(sessionInfo()),file.path(out,"sessionInfo.txt"))
utils::write.csv(data.frame(package=required,version=vapply(required,function(p) as.character(utils::packageVersion(p)),character(1))),file.path(out,"versions.csv"),row.names=FALSE)
# Exact, two-sided blocked randomization oracle for paired differences.
d <- data.frame(block=factor(rep(1:5,each=2)), g=factor(rep(c("A","B"),5)), y=as.vector(rbind(rep(0,5),1:5)))
sg <- as.matrix(expand.grid(rep(list(c(-1,1)),5))); null <- drop(sg %*% (1:5)); p <- mean(abs(null)>=15)
stopifnot(p==0.0625)
cfit <- coin::independence_test(y~g|block,data=d,distribution="exact",alternative="two.sided")
stopifnot(isTRUE(all.equal(as.numeric(coin::pvalue(cfit)),p,tolerance=1e-10)))
saveRDS(cfit,file.path(out,"coin_exact.rds"))
set.seed(172); f <- expand.grid(A=factor(1:2),B=factor(1:3),rep=1:12); f$y <- rnorm(nrow(f))+as.integer(f$A)*as.integer(f$B)
a <- agriRank::agri_rank(agriRank::agri_design(y~A*B,f,design="factorial"),method="ART")
saveRDS(list(omnibus=a$omnibus,alignment=summary(a$engine$raw),artc=summary(ARTool::art.con(a$engine$raw,"A:B",adjust="holm"))),file.path(out,"ART_reference.rds"))
q <- agriRank::agri_rank(agriRank::agri_design(y~A*B,f,design="factorial"),method="permuco",B=999,seed=172)
f$.agri_rank_y <- rank(f$y); set.seed(172); ref <- permuco::aovperm(.agri_rank_y~A+B+A:B,data=f,np=999)
stopifnot(isTRUE(all.equal(q$engine$raw$table,ref$table,tolerance=1e-10)),q$resampling==999)
saveRDS(list(adapter=q$omnibus,reference=ref),file.path(out,"permuco_reference.rds"))

writeLines("Script checks completed; consult report for open validation gates.",file.path(out,"completed.txt"))
