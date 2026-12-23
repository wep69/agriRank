\name{agri_rank_linear}
\alias{agri_rank_linear}
\title{Rank-based linear regression}
\usage{agri_rank_linear(formula, data)}
\arguments{\item{formula}{Linear-model formula with intercept.}\item{data}{Independent observations.}}
\description{Validated adapter to Rfit. Fixed block terms may enter the formula, but dependent errors and observation weights are not implemented.}
\value{Native Rfit object; not yet integrated with agri_np_bootstrap.}
\examples{if(requireNamespace("Rfit",quietly=TRUE)) {
 d <- data.frame(x=1:12,y=c(2,4,5,8,9,12,14,17,18,22,24,26))
 agri_rank_linear(y~x,d)
}}
