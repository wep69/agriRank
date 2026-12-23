\name{agri_rankings_bootstrap}
\alias{agri_rankings_bootstrap}
\title{Bootstrap stability of within-block rankings}
\usage{agri_rankings_bootstrap(x,
  B = 1999L, level = .95, seed = 1, parallel = FALSE,
  min_valid = .8, keep_replicates = FALSE)}
\arguments{
\item{x}{An agri_rankings object.}
\item{B}{Number of replicates (at least two).}
\item{level}{Confidence level.}
\item{seed}{Integer seed; NULL only for serial execution.}
\item{parallel}{Use configured parallel backend.}
\item{min_valid}{Minimum jointly valid fraction.}
\item{keep_replicates}{Keep target-by-replicate matrix, including failed draws.}
}
\description{Bootstrap stability of within-block rankings.}
\details{Resamples whole independent ranking blocks. Pairwise shares include half credit for ties and condition on joint observation. Pairs with fewer than two co-observed blocks are omitted and counted. If any eligible pair disappears, the joint replicate fails. Complete designs also return mean-rank uncertainty and descriptive bootstrap first-place frequencies (ties split). Rank quantiles are descriptive stability ranges, not calibrated confidence sets. No global rank for incomplete layouts.}
\value{A list containing a table, replicate diagnostics, sampling scope, and optionally the full replicate matrix.}\n\examples{
d <- expand.grid(block=1:6,item=c("A","B","C"))
d$y <- d$block+match(d$item,c("A","B","C"))
x <- agri_rankings(y~item,d,block="block",worth=FALSE)
agri_rankings_bootstrap(x,B=19)
}
