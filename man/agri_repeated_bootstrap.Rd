\name{agri_repeated_bootstrap}
\alias{agri_repeated_bootstrap}
\title{Subject bootstrap for complete repeated measurements}
\usage{agri_repeated_bootstrap(data, response, subject, time, between = NULL,
  B = 1999L, level = .95, seed = 1, parallel = FALSE,
  min_valid = .8, keep_replicates = FALSE)}
\arguments{
\item{data}{Long data frame.}
\item{response}{Numeric response column name.}
\item{subject}{Globally unique subject identifier column.}
\item{time}{Occasion column name.}
\item{between}{Optional fixed between-subject group columns.}
\item{B}{Number of replicates (at least two).}
\item{level}{Confidence level.}
\item{seed}{Integer seed; NULL only for serial execution.}
\item{parallel}{Use configured parallel backend.}
\item{min_valid}{Minimum jointly valid fraction.}
\item{keep_replicates}{Keep target-by-replicate matrix, including failed draws.}
}
\description{Subject bootstrap for complete repeated measurements.}
\details{Resamples whole trajectories within between-subject groups. Requires unique subject IDs across groups, common occasions and independent subjects. Relative marginal effects compare all group-occasion cells. Incomplete data require the specialized incomplete wild engine under its own assumptions. No adjustment for outer blocks or spatial dependence.}
\value{A list containing a table, replicate diagnostics, sampling scope, and optionally the full replicate matrix.}\n\examples{
d <- expand.grid(subject=1:8,time=1:3)
d$group <- ifelse(d$subject<=4,"A","B")
d$y <- d$subject+d$time
agri_repeated_bootstrap(d,"y","subject","time","group",B=19)
}
