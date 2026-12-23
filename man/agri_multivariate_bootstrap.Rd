\name{agri_multivariate_bootstrap}
\alias{agri_multivariate_bootstrap}
\title{Joint bootstrap of multivariate rank effects}
\usage{agri_multivariate_bootstrap(data, responses, factors, block = NULL, simultaneous = FALSE,
  B = 1999L, level = .95, seed = 1, parallel = FALSE,
  min_valid = .8, keep_replicates = FALSE)}
\arguments{
\item{data}{Wide data frame; one row per independent unit or block-treatment combination.}
\item{responses}{At least two response column names.}
\item{factors}{Fixed treatment factor column names.}
\item{block}{Optional complete independent block identifier.}
\item{simultaneous}{Use simultaneous centered fixed-scale intervals across all targets.}
\item{B}{Number of replicates (at least two).}
\item{level}{Confidence level.}
\item{seed}{Integer seed; NULL only for serial execution.}
\item{parallel}{Use configured parallel backend.}
\item{min_valid}{Minimum jointly valid fraction.}
\item{keep_replicates}{Keep target-by-replicate matrix, including failed draws.}
}
\description{Joint bootstrap of multivariate rank effects.}
\details{All responses use the same source indices. Independent treatment cells or independent complete blocks only. Requires complete numeric responses and treatment grid. Returns covariance across all response-cell targets and optional simultaneous centered fixed-scale maximum-deviation intervals. Not a MANOVA omnibus test; no subject, spatial or nested adjustments.}
\value{A list containing a table, replicate diagnostics, sampling scope, and optionally the full replicate matrix.}\n\examples{
d <- expand.grid(block=1:6,trt=c("A","B"))
d$y <- seq_len(nrow(d)); d$z <- 2*d$y
agri_multivariate_bootstrap(d,c("y","z"),"trt",block="block",B=19)
}
