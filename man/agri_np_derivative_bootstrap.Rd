\name{agri_np_derivative_bootstrap}
\alias{agri_np_derivative_bootstrap}
\title{Bootstrap finite-difference derivatives using paired predictions from the same refit}
\description{Bootstrap finite-difference derivatives using paired predictions from the same refit. Boundary differences are one-sided. Not a derivative of an integer decision curve. Smoothing bias and cluster validity require calibration.}
\usage{
agri_np_derivative_bootstrap(object, predictor = NULL, n = 100L,
 fixed = list(), h = NULL, B = 1999L, level = .95, seed = 1,
 cluster = NULL, simultaneous = TRUE, parallel = FALSE,
 min_valid = .8, keep_replicates = FALSE)
}
\arguments{
  \item{object}{Continuous agri_np_reg_fit.}
  \item{predictor}{Numeric focal predictor.}
  \item{n}{Grid size.}
  \item{fixed}{Named fixed covariates.}
  \item{h}{Positive finite difference step.}
  \item{cluster}{Independent cluster column; defaults to fitted block.}
  \item{simultaneous}{Use joint maximum-deviation band.}
  \item{B}{Number of bootstrap replicates.}
  \item{level}{Pointwise or simultaneous confidence level.}
  \item{seed}{Random seed.}
  \item{parallel}{Use the shared parallel executor.}
  \item{min_valid}{Minimum valid replicate proportion.}
  \item{keep_replicates}{Retain target-by-replicate matrix.}
}
\value{A list with a table of estimates and uncertainty, a replicate ledger and method metadata.}
\examples{
d <- data.frame(x=rep(1:8,each=3))
d$y <- 2*d$x + rep(c(-1,0,1),8)
f <- agri_np_regression(y~x,d,method="smoothing_spline")
agri_np_derivative_bootstrap(f,B=19,n=10,simultaneous=FALSE)
}
