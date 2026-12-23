\name{agri_np_group_curves}
\alias{agri_np_group_curves}
\title{Conditional curves and pairwise contrasts on common support}
\usage{agri_np_group_curves(object,predictor,group,fixed=list(),n=50L,
 B=0L,level=.95,seed=1,min_valid=.8)}
\arguments{\item{object}{Continuous agriRank regression fit.}\item{predictor}{Numeric modeled predictor name.}\item{group}{Modeled factor name.}\item{fixed}{Named list giving every remaining predictor, block and coordinate.}\item{n}{Grid size per level.}\item{B}{Zero or number of independent cases bootstrap replicates.}\item{level}{Band confidence level.}\item{seed}{Random seed.}\item{min_valid}{Minimum valid fraction.}}
\description{Evaluates each group on its common observed numeric range within the fixed qualitative stratum. Differences are group1 minus group2 on the response scale. Other numeric covariates are fixed, not averaged; joint support is not guaranteed. For independent plots, optional common bootstrap draws give two separate exploratory simultaneous bands, one for all curves and one for all contrasts. No global interaction test or inference for blocked/spatial fits is implied.}
\value{Curves, pairwise contrasts, common range, fixed values and optional bootstrap ledger.}
\examples{if(requireNamespace("mgcv",quietly=TRUE)) {
 d <- expand.grid(x=0:7,g=factor(c("A","B")),r=1:3)
 d$y <- 4+d$x*(1+(d$g=="B"))+sin(d$r)
 f <- agri_np_regression(y~x+g,d,method="gam",gam_structure="varying",k=4)
 agri_np_group_curves(f,"x","g",n=10)
 d$x[d$g=="B"] <- d$x[d$g=="B"]+2
 f <- agri_np_regression(y~x+g,d,method="gam",gam_structure="varying",k=4)
 agri_np_group_curves(f,"x","g",n=8)
}}
