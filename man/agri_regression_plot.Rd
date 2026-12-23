\name{agri_regression_plot}
\alias{agri_regression_plot}
\title{Stored regression curves}
\usage{
agri_regression_plot(x, predictor = NULL, group = NULL,
  observed = NULL, response = NULL, predictor_unit = NULL,
  response_unit = NULL, interval_label = NULL, facet = FALSE)
}
\arguments{
\item{x}{Stored prediction data frame, dose-growth, plateau or curve CLD result.}
\item{predictor}{Numeric predictor column for a data frame.}
\item{group}{Optional curve group column.}
\item{observed}{Optional observed data with compatible columns.}
\item{response}{Observed response column, also used as axis label.}
\item{predictor_unit}{Optional predictor unit.}
\item{response_unit}{Optional response unit.}
\item{interval_label}{Description of stored intervals when not present in metadata.}
\item{facet}{Use fixed-scale panels. Curve letters with multiple groups always use panels.}
}
\description{Plots stored estimates and intervals on the evaluated grid, with optional observed points. Curve letters are accepted only from a stored curve CLD and must align with predictions. No refitting, extrapolation or new statistical decision.}
\value{An editable ggplot object. No inference is recalculated.}
\examples{
d <- data.frame(dose = 1:4, fit = c(2,4,5,5),
  lower = c(1,3,4,4), upper = c(3,5,6,6))
agri_regression_plot(d, "dose", interval_label = "Illustrative limits")
}
