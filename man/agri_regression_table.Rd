\name{agri_regression_table}
\alias{agri_regression_table}
\title{Editorial regression summaries}
\usage{
agri_regression_table(x, what = c("metrics", "predictions",
  "coefficients", "curve", "optimum", "diagnostics"), result = NULL,
  digits = 3L, decimal_mark = ".", response_unit = NULL,
  predictor_unit = NULL)
}
\arguments{
\item{x}{Stored nonparametric, dose-growth or plateau regression fit.}
\item{what}{Requested component.}
\item{result}{Optional previously computed data frame, for example an optimum or diagnostic table.}
\item{digits}{Decimal places for ordinary numeric columns.}
\item{decimal_mark}{Decimal separator, dot or comma.}
\item{response_unit}{Response unit, for metadata.}
\item{predictor_unit}{Predictor unit, for metadata.}
}
\description{Formats existing coefficients, curves, predictions, diagnostics or optima, without initiating resampling. For components not stored in the fit, supply an explicit result.}
\value{An agri_publication_table list with raw, display, and metadata; no inference is recalculated.}
\examples{
d <- data.frame(dose = rep(1:6, each=2), y = rep(c(2,4,6,8,8,8), each=2))
f <- agri_np_plateau(y ~ dose, d)
agri_regression_table(f, "coefficients")
}
