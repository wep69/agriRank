\name{agri_np_plateau}
\alias{agri_np_plateau}
\alias{predict.agri_np_plateau}
\title{Increasing linear and quadratic plateau dose-response models}
\usage{agri_np_plateau(formula, data, model=c("linear_plateau","quadratic_plateau"),
 weights=NULL, B=0L, level=.95, seed=1, min_valid=.8, n=100L)
\method{predict}{agri_np_plateau}(object,newdata=NULL,...)}
\arguments{\item{formula}{Simple response ~ dose formula.}\item{data}{Independent plots.}\item{model}{Increasing linear or quadratic plateau.}\item{weights}{Positive observation weights.}\item{B}{Zero for point fit or number of bootstrap replicates.}\item{level}{Confidence level.}\item{seed}{Random seed.}\item{min_valid}{Minimum valid bootstrap fraction.}\item{n}{Grid size.}\item{object}{Plateau fit.}\item{newdata}{Numeric doses within observed support.}\item{...}{Reserved.}}
\description{Weighted profile least squares with nonnegative response slope and breakpoint restricted between the second and penultimate observed doses. Grid and local refinement are numerical approximations, not a guarantee of a unique optimum. Stratified bootstrap preserves fixed dose counts and requires two independent plots per dose. Percentile intervals are exploratory, especially near boundaries and weak identification. Not for blocked or repeated plots.}
\value{A list with parameters, curve, observed data, fitted values, profile and bootstrap diagnostics.}
\examples{d <- data.frame(x=rep(0:6,each=3))
 d$y <- 3+2*pmin(d$x,3.5)
 f <- agri_np_plateau(y~x,d)
 predict(f,c(1,3,5))
 d$y <- 12-.5*pmax(3.5-d$x,0)^2
 agri_np_plateau(y~x,d,model="quadratic_plateau")
 d$y <- d$y+sin(seq_len(nrow(d)))*.1
 agri_np_plateau(y~x,d,weights=rep(c(1,2,1),7))}
