\name{agri_interaction}
\alias{agri_interaction}
\title{Factorial differences of differences}
\description{Tests interaction contrasts rather than testing whether separate simple-effect p-values disagree.}
\usage{agri_interaction(x, factors = NULL, B = NULL, seed = NULL,
  adjust = "holm", level = .95)}
\arguments{
\item{x}{A full categorical factorial agri_rank_fit, independent or single-block-stratum.}
\item{factors}{At least two factors. Default all. ART currently supports only the full factorial interaction.}
\item{B}{Bootstrap budget for generic relative-effect contrasts.}
\item{seed}{Bootstrap seed.}
\item{adjust}{P-value adjustment across all requested interaction contrasts.}
\item{level}{Pointwise confidence level.}
}
\details{For ART, the function delegates differences of differences to ARTool with interaction=TRUE, using the ordinary ART alignment for the interaction term. This differs from ART-C simple pairwise contrasts. For other supported fits, the function constructs tensor products of differences on the full cell grid, conditioned on the remaining factors, and delegates to the exploratory weighted relative-effect bootstrap Wald contrast. These two routes do not test the same estimand. Generic inference remains exploratory until calibrated; intervals are pointwise, not simultaneous. No omnibus significance screen is applied.}
\value{Data frame of interaction contrasts, p-values, adjustment and estimand metadata.}
\references{Elkin et al. (2021), doi:10.1145/3472749.3474784.}
\examples{
set.seed(13)
d <- expand.grid(A=factor(c("a","b")),B=factor(c("x","y")),rep=1:8)
d$y <- rnorm(nrow(d))
if (requireNamespace("ARTool",quietly=TRUE) && requireNamespace("emmeans",quietly=TRUE)) {
  f <- np_factorial(y~A*B,d,method="ART")
  agri_interaction(f)
  agri_interaction(f,adjust="bonferroni")
  agri_interaction(f,level=.9)
}
}
