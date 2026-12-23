\name{agri_boot_interval}
\alias{agri_boot_interval}
\title{Pointwise bootstrap intervals from supplied statistics}
\usage{
agri_boot_interval(point, draws, level = .95,
  method = c("percentile", "basic", "normal", "bca", "studentized"),
  jackknife = NULL, se = NULL, replicate_se = NULL, min_valid = .8)
}
\arguments{
\item{point}{Finite vector of observed estimates. Optional names identify targets.}
\item{draws}{Numeric matrix with targets in rows, joint replicates in columns.}
\item{level}{Pointwise confidence level.}
\item{method}{Interval method. Normal intervals are bias corrected.}
\item{jackknife}{For BCa, complete matrix of delete-one independent exchangeable unit estimates (rows match targets, columns match deleted units).}
\item{se}{For studentized intervals, positive observed standard errors, one per target.}
\item{replicate_se}{Positive replicate standard errors, same dimensions and order as draws.}
\item{min_valid}{Minimum jointly valid proportion; NULL removes the proportion threshold but at least two complete replicates remain necessary.}
}
\description{Computes five classical pointwise intervals using supplied estimates. No automatic fallback or clipping of limits.}
\details{The caller must establish the validity of the resampling design, estimator regularity and the alignment of all inputs. BCa uses the strict-less bias convention and delete-one acceleration; degenerate jackknife values and unresolved adjusted tails are rejected. Stratified and complex designs require an appropriate separate influence-function adapter and are not automatically supported. Studentization uses replicate-specific standard errors, not a single bootstrap standard deviation. Invalid columns are discarded jointly across targets; all jackknife estimates must be finite. Quantile interpolation uses R type 7, so results may differ slightly from boot::boot.ci. Intervals are not simultaneous.}
\value{Data frame containing estimates, limits, bootstrap standard errors and biases, method, level, requested and valid replicates, and BCa diagnostics. Attributes identify valid replicate indices and quantile convention.}
\examples{
x <- c(2, 4, 5, 7, 8, 10, 13, 16)
set.seed(42)
b <- replicate(999, {z <- sample(x, replace = TRUE); c(mean(z), sd(z)/sqrt(length(z)))})
j <- matrix(vapply(seq_along(x), function(i) mean(x[-i]), numeric(1)), nrow = 1)
agri_boot_interval(mean(x), b[1, , drop = FALSE], method = "percentile")
agri_boot_interval(mean(x), b[1, , drop = FALSE], method = "bca", jackknife = j)
agri_boot_interval(mean(x), b[1, , drop = FALSE], method = "studentized",
  se = sd(x)/sqrt(length(x)), replicate_se = b[2, , drop = FALSE])
}
