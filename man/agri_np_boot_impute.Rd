\name{agri_np_boot_impute}
\alias{agri_np_boot_impute}
\title{Bootstrap followed by multiple imputation of incomplete independent observations}
\description{Bootstrap followed by multiple imputation of incomplete independent observations. Every replicate re-imputes then pools predictions on a common grid. No cluster, weight, MAR verification or MNAR model is implemented. Calibration is needed; increase m to assess Monte Carlo sensitivity.}
\usage{
agri_np_boot_impute(formula, data, newdata, method = "gam", m = 5L,
 mice_method = "pmm", B = 999L, level = .95, seed = 1,
 parallel = FALSE, min_valid = .8, keep_replicates = FALSE)
}
\arguments{
  \item{formula}{Regression formula.}
  \item{data}{Incomplete independent rows only.}
  \item{newdata}{Fixed prediction grid.}
  \item{method}{Regression engine.}
  \item{m}{Number of imputations per resample.}
  \item{mice_method}{MICE imputation method.}
  \item{B}{Number of bootstrap replicates.}
  \item{level}{Pointwise or simultaneous confidence level.}
  \item{seed}{Random seed.}
  \item{parallel}{Use the shared parallel executor.}
  \item{min_valid}{Minimum valid replicate proportion.}
  \item{keep_replicates}{Retain target-by-replicate matrix.}
}
\value{A list with a table of estimates and uncertainty, a replicate ledger and method metadata.}
\examples{
\donttest{
if (requireNamespace("mice", quietly=TRUE)) {
 set.seed(1)
 d <- data.frame(x = seq(0, 10, length.out = 24))
 d$y <- 2 + 0.5 * d$x + sin(d$x) + rnorm(24, sd = 0.2)
 d$y[c(2, 10)] <- NA
 agri_np_boot_impute(y ~ x, d, data.frame(x = 2:7),
   method = "smoothing_spline", m = 3, B = 19)
}
}
}
