\name{agri_decision_plot}
\alias{agri_decision_plot}
\title{Plot stored finite-grid decisions}
\usage{
agri_decision_plot(x, predictors, units = NULL, utility_unit = NULL,
  interval_label = NULL)
}
\arguments{
\item{x}{Stored optimum-set, surface-candidate or dose-decision result, or its table.}
\item{predictors}{One or two distinct numeric predictor columns.}
\item{units}{Optional one unit per predictor.}
\item{utility_unit}{Optional utility unit.}
\item{interval_label}{Stored interval description, when limits are supplied.}
}
\description{Displays evaluated combinations, stored point optima and candidate-set membership. One-dimensional decisions use points and optional intervals; two-dimensional decisions use a point map, not interpolated contours. Price scenarios are faceted.}
\value{An editable ggplot object; no statistical computation is repeated.}
\examples{
d <- data.frame(dose=1:4,utility=c(1,3,3,2),optimal=c(FALSE,TRUE,TRUE,FALSE))
agri_decision_plot(d,"dose")
d2 <- rbind(transform(d,scenario="A"),transform(d,scenario="B"))
agri_decision_plot(d2,"dose")
s <- data.frame(N=c(0,1,0),P=c(0,0,1),utility=1:3,point_optimal=c(FALSE,FALSE,TRUE))
agri_decision_plot(s,c("N","P"))
}
