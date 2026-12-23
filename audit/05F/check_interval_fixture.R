# Run after devtools::load_all(".") from the package root.
base <- "audit/05F"
d <- read.csv(file.path(base,"interval_fixture.csv"))
x <- c(2,4,5,7,8,10,13,16)
p <- mean(x); j <- matrix(vapply(seq_along(x),function(i) mean(x[-i]),numeric(1)),nrow=1)
expected <- rbind(  percentile=c(5.25,11.131250000000023),
  basic=c(5.1187499999999773,11),
  normal=c(5.1059202039370017,11.177936567417268),
  bca=c(5.375,11.375),
  studentized=c(4.6891166270717424,13.291718362024257))
for (m in rownames(expected)) {
  ans <- agri_boot_interval(p,matrix(d$estimate,nrow=1),method=m,jackknife=j,
    se=sd(x)/sqrt(length(x)),replicate_se=matrix(d$se,nrow=1))
  stopifnot(isTRUE(all.equal(c(ans$lower,ans$upper),as.numeric(expected[m,]),tolerance=1e-9)))
}
cat("Five fixed-fixture numerical comparisons passed. Coverage still requires simulation.\n")
