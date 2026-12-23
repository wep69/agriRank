# Benchmark scope and references
- rankFD, https://search.r-project.org/CRAN/refmans/rankFD/html/rankFD.html : match H0p/H0F and weighted/unweighted estimands.
- ARTool, https://cran.rstudio.com/web/packages/ARTool/refman/ARTool.html : ART-C for multifactor comparisons; compare identical contrasts and adjustment families, not all marginal tests. Existing protocols in audit/02B and audit/02C.
- boot.ci, https://stat.ethz.ch/R-manual/R-devel/library/boot/html/boot.ci.html : percentile, basic and BCa interpolation differs from agriRank type 7; only normal interval equality is a gate here.
- quantreg, https://cran.r-project.org/package=quantreg : match tau, weights, formula and prediction grid.
Elapsed time is descriptive wall time, not a speed ranking. Run on same R version, hardware, data and replicate budget; use repeated timings and record failures before claiming comparative performance. Missing dependency is not pass. All R benchmarks pending.
