\name{agri_equivalence}
\alias{agri_equivalence}
\title{Exploratory superiority-margin tests}
\description{Reference comparisons for equivalence, noninferiority or nonsuperiority on the centered probability-of-superiority scale.}
\usage{agri_equivalence(x, reference, lower = NULL, upper = NULL, factor = NULL,
  by = NULL, type = c("equivalence", "noninferiority", "nonsuperiority"),
  alpha = .05, adjust = "holm")}
\arguments{
\item{x}{A fitted agri_rank_fit with independent observations or complete unreplicated blocks.}
\item{reference}{Explicit reference treatment level.}
\item{lower, upper}{Prespecified substantive margins strictly inside (-0.5, 0.5); supply both for equivalence, lower only for noninferiority and upper only for nonsuperiority.}
\item{factor}{One comparison factor; remaining factors condition the comparison.}
\item{by}{Conditioning factors.}
\item{type}{Hypothesis type.}
\item{alpha}{One-sided significance level, below 0.5.}
\item{adjust}{A stats::p.adjust method, across all reference comparisons and strata.}
}
\details{The effect is superiority probability minus 0.5, with half credit for ties. For independent observations, variance is estimated from two samples of rank placements using a Welch-type t approximation; for blocks, from the within-block superiority scores using a t approximation. These estimands differ. No raw-unit margin or ratio is implied. Equivalence uses the larger of the two one-sided p-values; multiplicity adjustment then operates on the composite p-values. Pointwise unadjusted intervals are reported at 1-2 alpha; they do not encode the multiplicity-adjusted decision. Fewer than five observations per group or block pairs and zero variance yield no inference. Small samples are flagged. Failure to reject nonequivalence is inconclusive, not proof of difference. The method is exploratory pending calibration; the design and scientific margin must be justified before analysis. No bootstrap or missing-block extrapolation is implied.}
\value{Data frame of estimands, margins, sample sizes, uncertainty, raw and adjusted p-values, status and exploratory decision.}
\references{Lakens D (2017). Equivalence tests. doi:10.1177/1948550617697177.}
\examples{
set.seed(42)
d <- data.frame(g=factor(rep(c("control","new"),each=30)),y=rnorm(60))
f <- np_crd(y~g,d)
agri_equivalence(f, "control", -.15, .15)
agri_equivalence(f, "control", lower=-.10,type="noninferiority")
agri_equivalence(f, "control", upper=.10,type="nonsuperiority")
}
