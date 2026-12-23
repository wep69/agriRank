\name{agri_factorial_pairs}
\alias{agri_factorial_pairs}
\title{Directional factorial pairwise comparisons}
\description{Returns comparisons of each requested categorical factor within all combinations of the remaining factors, with explicit multiplicity families.}
\usage{agri_factorial_pairs(x, factors = NULL, method = c("auto", "wilcoxon", "artc"),
  adjust = "holm", scope = c("global", "direction", "stratum"), level = .95)}
\arguments{
\item{x}{A full categorical factorial agri_rank_fit, independent or single-block-stratum.}
\item{factors}{Names of comparison factors; default all.}
\item{method}{Auto chooses ART-C for an ART fit, otherwise Wilcoxon. Explicit choices are wilcoxon or artc.}
\item{adjust}{P-value adjustment.}
\item{scope}{Global across all directions and strata, per direction, or per direction and stratum.}
\item{level}{Pointwise confidence level for ART-C.}
}
\details{No omnibus significance screening is applied; contrasts may be prespecified. Scope is chosen by the researcher, not by observed p-values. Undefined comparisons remain in the planned family. The function does not generate letters. Native wild simultaneous p-values cannot be treated as raw p-values here. Wilcoxon comparisons preserve complete pairs when blocks are declared; ART-C uses the fitted random effects and is on the aligned-rank scale.}
\value{Long comparison table with direction, conditioning stratum, family, raw and adjusted p-values.}
\examples{
set.seed(12)
d <- expand.grid(A=factor(c("a","b")),B=factor(c("x","y")),rep=1:8)
d$y <- rnorm(nrow(d))
if (requireNamespace("ARTool",quietly=TRUE) && requireNamespace("emmeans",quietly=TRUE)) {
  f <- np_factorial(y~A*B,d,method="ART")
  agri_factorial_pairs(f)
  agri_factorial_pairs(f,factors="A",scope="direction")
  agri_factorial_pairs(f,method="wilcoxon",scope="stratum")
}
}
