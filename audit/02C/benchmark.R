# Run after installing the corresponding snapshot and optional packages.
args <- commandArgs(trailingOnly=TRUE)
out <- if(length(args)) args[1] else "results-02C"
dir.create(out,recursive=TRUE,showWarnings=FALSE)
required <- c("agriRank","multcompView","emmeans")
missing <- required[!vapply(required,requireNamespace,logical(1),quietly=TRUE)]
if(length(missing)) stop("Missing packages: ",paste(missing,collapse=", "))
writeLines(capture.output(sessionInfo()),file.path(out,"sessionInfo.txt"))
utils::write.csv(data.frame(package=required,version=vapply(required,function(p) as.character(utils::packageVersion(p)),character(1))),file.path(out,"versions.csv"),row.names=FALSE)
# Non-transitive non-rejection: A~B, B~C, A differs from C.
p <- data.frame(group1=c("A","A","B"),group2=c("B","C","C"),p_adjusted=c(.4,.01,.4))
l <- agriRank::agri_cld(p); letters_by <- setNames(strsplit(l$letter,""),l$group)
shares <- function(a,b) length(intersect(letters_by[[a]],letters_by[[b]]))>0
stopifnot(shares("A","B"),shares("B","C"),!shares("A","C"))
for (bad in list(p[-1,],transform(p,p_adjusted=c(.4,NA,.4)),p[c(1,1,3),])) stopifnot(inherits(try(agriRank::agri_cld(bad),silent=TRUE),"try-error"))
# Boundary policy explicitly recorded, not certified until the inferential contract is chosen.
boundary <- p; boundary$p_adjusted[2] <- .05
saveRDS(list(nontransitive=l,boundary=agriRank::agri_cld(boundary)),file.path(out,"cld_reference.rds"))
set.seed(173); d <- expand.grid(A=factor(1:3),B=factor(1:2),C=factor(1:2),rep=1:8); d$y <- rnorm(nrow(d))+as.integer(d$A)*as.integer(d$B)*as.integer(d$C)
m <- lm(y~A*B*C,data=d)
for (v in c("A","B","C")) {
  others <- setdiff(c("A","B","C"),v)
  e <- emmeans::emmeans(m,specs=v,by=others)
  z <- as.data.frame(summary(emmeans::contrast(e,method="pairwise",adjust="holm"),infer=c(TRUE,TRUE)))
  expected <- choose(nlevels(d[[v]]),2)*prod(vapply(d[others],nlevels,integer(1)))
  stopifnot(nrow(z)==expected,all(is.finite(z$p.value)))
  utils::write.csv(z,file.path(out,paste0("emmeans_",v,".csv")),row.names=FALSE)
}
# The Gaussian reference illustrates family construction only, not rank-inference equivalence.

writeLines("Script checks completed; consult report for open validation gates.",file.path(out,"completed.txt"))
