\name{agri_factorial_cld}
\alias{agri_factorial_cld}
\title{Directional compact letters for categorical factorials}
\usage{agri_factorial_cld(x,method=c("auto","wilcoxon","artc"),adjust="holm",
 scope=c("global","direction","stratum"),alpha=.05)}
\arguments{\item{x}{A fitted agriRank categorical factorial.}\item{method}{Comparison route. Auto selects ART-C for ART fits and Wilcoxon otherwise.}\item{adjust}{P-value adjustment method.}\item{scope}{Adjustment family scope.}\item{alpha}{Strict rejection threshold.}}
\description{Computes all conditional directional comparisons from the fit and verifies that every rejected pair has disjoint letters and every nonrejected pair shares a token. Factor order follows the declared predictors. The first direction uses lowercase, the second uppercase and the third Greek tokens. Tokens beyond the first alphabet cycle have numeric suffixes; spaces delimit tokens and vertical bars delimit directions. Letters are not equivalence and do not test the overall interaction. Interpret the global interaction before requesting directional comparisons; this function does not impose an automatic omnibus significance gate. Descriptive medians and quartiles need not be the inferential estimand. Global adjustment is the default. Complete finite responses and a complete factorial grid are required.}
\value{A list of cell summaries, original comparisons, factors, alpha, caption and observed responses.}
\examples{if(requireNamespace("multcompView",quietly=TRUE) && requireNamespace("ARTool",quietly=TRUE)) {
 d <- expand.grid(A=factor(c("a","b")),B=factor(c("x","y")),r=1:6)
 d$y <- as.numeric(d$A)*d$r+as.numeric(d$B)
 f <- np_factorial(y~A*B,d,method="ART")
 agri_factorial_cld(f,method="wilcoxon")
}}
