\name{agri_multienv_bootstrap}
\alias{agri_multienv_bootstrap}
\title{Equal-environment relative-effect bootstrap}
\usage{agri_multienv_bootstrap(data, response, environment, block, factors,
  scope = c("observed", "population"), B = 1999L, level = .95, seed = 1, parallel = FALSE,
  min_valid = .8, keep_replicates = FALSE)}
\arguments{
\item{data}{Long data frame.}
\item{response}{Numeric response column name.}
\item{environment}{Environment column name.}
\item{block}{Block column name, nested within environment.}
\item{factors}{Treatment factor column names.}
\item{scope}{Observed environments or population of independent environments.}
\item{B}{Number of replicates (at least two).}
\item{level}{Confidence level.}
\item{seed}{Integer seed; NULL only for serial execution.}
\item{parallel}{Use configured parallel backend.}
\item{min_valid}{Minimum jointly valid fraction.}
\item{keep_replicates}{Keep target-by-replicate matrix, including failed draws.}
}
\description{Equal-environment relative-effect bootstrap.}
\details{Observed scope resamples complete independent blocks separately within fixed environments. Population scope resamples entire independent environment estimates, without a second resampling level; requires representative exchangeable environments with comparable sampling protocols. The estimand is the equal-weight average of within-environment relative effects, not a pooled rank or mixed-model genotype by environment interaction. No spatial adjustment.}
\value{A list containing a table, replicate diagnostics, sampling scope, and optionally the full replicate matrix.}\n\examples{
d <- expand.grid(env=1:3,block=1:4,trt=c("A","B"))
d$y <- d$env+d$block+as.numeric(d$trt)
agri_multienv_bootstrap(d,"y","env","block","trt",B=19)
}
