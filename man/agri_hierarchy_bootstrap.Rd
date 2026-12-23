\name{agri_hierarchy_bootstrap}
\alias{agri_hierarchy_bootstrap}
\title{Whole-block bootstrap for complete hierarchical factorial trials}
\usage{agri_hierarchy_bootstrap(data, response, block, factors,
  B = 1999L, level = .95, seed = 1, parallel = FALSE,
  min_valid = .8, keep_replicates = FALSE)}
\arguments{
\item{data}{Long data frame.}
\item{response}{One numeric response column name.}
\item{block}{One independent outer block column name.}
\item{factors}{Fixed treatment factor column names.}
\item{B}{Number of replicates (at least two).}
\item{level}{Confidence level.}
\item{seed}{Integer seed; NULL only for serial execution.}
\item{parallel}{Use configured parallel backend.}
\item{min_valid}{Minimum jointly valid fraction.}
\item{keep_replicates}{Keep target-by-replicate matrix, including failed draws.}
}
\description{Whole-block bootstrap for complete hierarchical factorial trials.}
\details{Complete split-plot, split-split and strip layouts with one observation per outer block and treatment combination only. User must establish independent sampled outer blocks. All fixed treatment allocations are preserved, not independently resampled. Pointwise equal-cell relative effects; not a randomization test, stratum-specific test or fixed-block inference. No spatial adjustment.}
\value{A list containing a table, replicate diagnostics, sampling scope, and optionally the full replicate matrix.}\n\examples{
d <- expand.grid(block=1:5, A=1:2, B=1:2)
d$y <- seq_len(nrow(d))
agri_hierarchy_bootstrap(d,"y","block",c("A","B"),B=19)
}
