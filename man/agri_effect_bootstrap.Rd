\name{agri_effect_bootstrap}
\alias{agri_effect_bootstrap}
\title{Joint bootstrap for empirical relative effects and contrasts}
\usage{
agri_effect_bootstrap(x, C = NULL, estimand = c("weighted", "unweighted"),
  B = 1999L, level = .95, seed = 1,
  method = c("percentile", "basic", "normal", "simultaneous"),
  parallel = FALSE, min_valid = .8, keep_replicates = FALSE)
}
\arguments{
\item{x}{A relative-effect fit with independent treatment cells or independent complete unreplicated blocks.}
\item{C}{Optional zero-sum contrast matrix, with columns in treatment-cell order or exact cell names.}
\item{estimand}{Observation-weighted pooled or equal-cell-weighted empirical relative effects.}
\item{B}{Number of bootstrap replicates.}
\item{level}{Confidence level.}
\item{seed}{Integer seed; NULL only in serial mode.}
\item{method}{Pointwise percentile, basic, normal, or simultaneous maximum standardized deviation.}
\item{parallel}{Use the configured future plan if available.}
\item{min_valid}{Minimum fraction of jointly valid replicates.}
\item{keep_replicates}{Retain the target-by-replicate matrix, including invalid columns.}
}
\description{Resamples treatment cells or complete blocks jointly and evaluates the same empirical mixture in every replicate.}
\details{Exploratory inference, not the omnibus estimand automatically. Only simultaneous contrasts with positive bootstrap SE produce centered fixed-scale maximum-statistic p-values. This is not a constrained-null or replicate-studentized test. BCa and studentization are not automated for these rank estimands. Calibration and a valid population of sampling units are required. Complex dependence and engine-specific effects are rejected. Pointwise intervals are not multiplicity adjusted.}
\value{Data frame of estimates, uncertainty, methods, multiplicity families and replicate counts, with diagnostics attributes.}
\examples{
d <- data.frame(treatment = rep(c("A", "B"), each = 6),
  y = c(1,2,3,4,5,6,2,4,5,6,8,9))
f <- agri_rank(agri_design(y ~ treatment, d, "crd"))
agri_effect_bootstrap(f, B = 99)
agri_effect_bootstrap(f, estimand = "unweighted", B = 99, method = "basic")
agri_effect_bootstrap(f, C = matrix(c(1,-1),1), B = 99, method = "simultaneous")
}
