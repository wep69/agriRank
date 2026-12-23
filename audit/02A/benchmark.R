# Run after installing the corresponding snapshot and optional packages.
args <- commandArgs(trailingOnly=TRUE)
out <- if(length(args)) args[1] else "results-02A"
dir.create(out,recursive=TRUE,showWarnings=FALSE)
required <- c("agriRank","rankFD","nparcomp")
missing <- required[!vapply(required,requireNamespace,logical(1),quietly=TRUE)]
if(length(missing)) stop("Missing packages: ",paste(missing,collapse=", "))
writeLines(capture.output(sessionInfo()),file.path(out,"sessionInfo.txt"))
utils::write.csv(data.frame(package=required,version=vapply(required,function(p) as.character(utils::packageVersion(p)),character(1))),file.path(out,"versions.csv"),row.names=FALSE)
d <- data.frame(g=factor(c(rep("A",3),rep("B",5),rep("C",2))), y=c(1,2,2,2,3,4,4,5,1,5))
pair <- function(a,b) mean(outer(a,b,">")) + .5*mean(outer(a,b,"=="))
z <- split(d$y,d$g); w <- lengths(z)/nrow(d)
P <- outer(names(z),names(z),Vectorize(function(i,j) pair(z[[i]],z[[j]])))
weighted <- drop(P %*% w); unweighted <- rowMeans(P)
fit <- agriRank::agri_rank(agriRank::agri_design(y~g,d,design="crd"),method="kruskal")
e <- agriRank::agri_effects(fit)
stopifnot(isTRUE(all.equal(unname(e$relative_effect[match(names(z),e$cell)]), weighted,tolerance=1e-12)), max(abs(weighted-unweighted))>0)
utils::write.csv(data.frame(group=names(z),weighted,unweighted),file.path(out,"effect_oracle.csv"),row.names=FALSE)
for (eff in c("weighted","unweighted")) {
  r <- rankFD::rankFD(y~g,data=d,effect=eff,hypothesis="H0p")
  saveRDS(r,file.path(out,paste0("rankFD_",eff,".rds")))
}
n <- nparcomp::nparcomp(y~g,data=d,type="Tukey",asy.method="mult.t",alternative="two.sided",plot.simci=FALSE,info=FALSE)
saveRDS(n,file.path(out,"nparcomp.rds"))
# Raw external outputs are evidence for later estimand-matched comparison, not an equivalence test.

writeLines("Script checks completed; consult report for open validation gates.",file.path(out,"completed.txt"))
