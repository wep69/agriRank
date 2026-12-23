\name{agri_tte_bootstrap}
\alias{agri_tte_bootstrap}
\title{Bootstrap cumulative germination or emergence at common inspections}
\description{Bootstrap cumulative germination or emergence at common inspections. Requires complete contiguous intervals and a terminal right-censored count (possibly zero) for every independent unit. Counts are pooled within treatment. No extrapolation beyond observed inspections, Turnbull inference, or paired-block adjustment.}
\usage{
agri_tte_bootstrap(data, count, start, end, unit, by = NULL,
 B = 1999L, level = .95, seed = 1, parallel = FALSE,
 min_valid = .8, keep_replicates = FALSE)
}
\arguments{
  \item{data}{Grouped interval-count data.}
  \item{count,start,end,unit}{Column names for counts, interval endpoints and independent experimental unit.}
  \item{by}{Optional treatment column; units must be independent within groups.}
  \item{B}{Number of bootstrap replicates.}
  \item{level}{Pointwise or simultaneous confidence level.}
  \item{seed}{Random seed.}
  \item{parallel}{Use the shared parallel executor.}
  \item{min_valid}{Minimum valid replicate proportion.}
  \item{keep_replicates}{Retain target-by-replicate matrix.}
}
\value{A list with a table of estimates and uncertainty, a replicate ledger and method metadata.}
\examples{
d <- data.frame(u=rep(1:3,each=3),s=rep(c(0,2,4),3),
 e=rep(c(2,4,Inf),3),n=c(2,3,1,1,4,1,2,2,2))
agri_tte_bootstrap(d,"n","s","e","u",B=19)
}
