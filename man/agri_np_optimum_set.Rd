\name{agri_np_optimum_set}
\alias{agri_np_optimum_set}
\title{Candidate set for agronomic, economic or integer optima by simultaneous band inversion on a fixed feasible grid}
\description{Candidate set for agronomic, economic or integer optima by simultaneous band inversion on a fixed feasible grid. A maximum of predicted response minus known linear cost is used for economic utility, without assuming concavity. Bootstrap frequencies split ties and are not confidence probabilities. Coverage is conditional on valid bands and excludes off-grid decisions.}
\usage{
agri_np_optimum_set(object, newdata, objective = c("max", "min"),
 price_ratio = NULL, cost_predictor = NULL, B = 1999L, level = .95,
 seed = 1, cluster = NULL, parallel = FALSE, min_valid = .8,
 keep_replicates = FALSE)
}
\arguments{
  \item{object}{Fitted regression.}
  \item{newdata}{Fixed distinct feasible candidate rows, including a joint grid for surfaces.}
  \item{objective}{Maximize or minimize utility.}
  \item{price_ratio}{Optional known input/output price ratio.}
  \item{cost_predictor}{Column containing input quantity.}
  \item{cluster}{Independent resampling cluster; defaults to model block.}
  \item{B}{Number of bootstrap replicates.}
  \item{level}{Pointwise or simultaneous confidence level.}
  \item{seed}{Random seed.}
  \item{parallel}{Use the shared parallel executor.}
  \item{min_valid}{Minimum valid replicate proportion.}
  \item{keep_replicates}{Retain target-by-replicate matrix.}
}
\value{A list with a table of estimates and uncertainty, a replicate ledger and method metadata.}
\examples{
d <- data.frame(x=rep(1:8,each=3))
d$y <- 20-(d$x-4)^2+rep(c(-1,0,1),8)
f <- agri_np_regression(y~x,d,method="smoothing_spline")
agri_np_optimum_set(f,data.frame(x=1:8),B=19)
}
