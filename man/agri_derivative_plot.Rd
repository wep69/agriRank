\name{agri_derivative_plot}
\alias{agri_derivative_plot}
\title{Plot stored derivatives}
\usage{
agri_derivative_plot(x, predictor, predictor_unit = NULL,
  derivative_unit = NULL, interval_label = NULL)
}
\arguments{
\item{x}{Stored derivative bootstrap object or data frame containing derivative and optional lower and upper.}
\item{predictor}{Numeric predictor column.}
\item{predictor_unit}{Optional predictor unit.}
\item{derivative_unit}{Optional derivative unit.}
\item{interval_label}{Explicit stored interval description; object method used if available.}
}
\description{Displays a single stored derivative curve and optional ordered intervals at evaluated grid points. The zero reference does not determine significance or critical points.}
\value{An editable ggplot object; no statistical computation is repeated.}
\examples{
d <- data.frame(dose=1:4, derivative=c(2,1,0,-1))
agri_derivative_plot(d,"dose")
d$lower <- d$derivative-0.5; d$upper <- d$derivative+0.5
agri_derivative_plot(d,"dose",interval_label="Illustrative limits")
agri_derivative_plot(d[4:1,],"dose",derivative_unit="kg/ha per dose",
 interval_label="Illustrative limits")
}
