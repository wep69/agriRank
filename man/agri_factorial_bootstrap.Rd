\name{agri_factorial_bootstrap}
\alias{agri_factorial_bootstrap}
\title{Joint bootstrap for directional simple factorial contrasts}
\usage{
agri_factorial_bootstrap(x, factors = NULL,
  estimand = c("unweighted", "weighted"),
  scope = c("global", "direction", "stratum"), B = 1999L,
  level = .95, seed = 1, parallel = FALSE, min_valid = .8,
  keep_replicates = FALSE)
}
\arguments{
\item{x}{Fit with relative effects for a complete categorical factorial and independent units or complete unreplicated blocks.}
\item{factors}{Directions to compare; defaults to all treatment factors.}
\item{estimand}{Equal-cell-weighted or observation-weighted pooled empirical relative effect.}
\item{scope}{Simultaneous family: all contrasts, within comparison direction, or within direction and conditioning stratum.}
\item{B}{Number of replicates.}
\item{level}{Confidence level.}
\item{seed}{Integer random seed.}
\item{parallel}{Use the configured future plan.}
\item{min_valid}{Minimum jointly valid fraction.}
\item{keep_replicates}{Keep the replicate matrix.}
}
\description{Builds all simple pairwise contrasts across selected directions, conditional on all other treatment factors. Uses one shared resampling matrix.}
\details{Exploratory fixed-scale centered maximum-statistic inference. Does not test the omnibus interaction or substitute for ART-C, and does not guarantee familywise error control before calibration. The selected scope defines each family; only global scope targets all requested contrasts jointly. A zero-SE contrast prevents inference rather than silently omitting it.}
\value{Data frame with pair, direction, conditioning stratum, estimates, intervals, family identifiers, p-values and diagnostics attributes.}
\examples{
d <- expand.grid(A=c("a","b"), B=c("low","high"), rep=1:6)
d$y <- seq_len(nrow(d)) / 10 + sin(seq_len(nrow(d)))
if (requireNamespace("ARTool", quietly=TRUE)) {
  f <- agri_rank(agri_design(y ~ A * B, d, "factorial"), "art")
  agri_factorial_bootstrap(f, B=99)
  agri_factorial_bootstrap(f, B=99, scope="direction")
  agri_factorial_bootstrap(f, B=99, factors="A", scope="stratum")
}
}
