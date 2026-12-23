\name{agri_np_surface_candidates}
\alias{agri_np_surface_candidates}
\title{Agronomic and economic surface optimization on feasible grids}
\usage{agri_np_surface_candidates(object,predictors,fixed=list(),
 support=c("observed","hull"),n=40L,objective=c("max","min"),
 price_ratios=NULL,B=0L,level=.95,seed=1,min_valid=.8)}
\arguments{\item{object}{Continuous fitted agriRank regression.}\item{predictors}{Two distinct numeric modeled predictors.}\item{fixed}{Named fixed values for all other predictors, block and coordinates.}\item{support}{Observed combinations (default) or a grid inside their convex hull.}\item{n}{Grid size per axis for hull option.}\item{objective}{Maximize or minimize.}\item{price_ratios}{Optional two named nonnegative input/output price ratios, for maximization.}\item{B}{Zero or bootstrap replicate count.}\item{level}{Band level.}\item{seed}{Random seed.}\item{min_valid}{Minimum valid bootstrap fraction.}}
\description{Reports all tied finite-grid optima of the fitted response or net response in output-equivalent units. The hull is computed in the fixed qualitative stratum; interpolation across sparse regions is not guaranteed by hull membership. For independent plots, optional exploratory simultaneous bands give a set of candidate optima by band inversion. Prices are fixed. No extrapolation beyond the two-axis hull, global continuous optimum, or inference for blocked/spatial fits is claimed.}
\value{List containing feasible grid, fit, cost, utility, optimal indicator and optional candidate set and bootstrap diagnostics.}
\examples{if(requireNamespace("mgcv",quietly=TRUE)) {
 d <- expand.grid(x=0:5,z=0:5,r=1:3); d <- subset(d,x+z<=5)
 d$y <- 12-(d$x-2)^2-(d$z-2)^2+sin(d$r)*.1
 f <- agri_np_regression(y~x+z,d,method="gam",k=4)
 agri_np_surface_candidates(f,c("x","z"))
 agri_np_surface_candidates(f,c("x","z"),support="hull",n=12)
 agri_np_surface_candidates(f,c("x","z"),price_ratios=c(x=.2,z=.4))
}}
