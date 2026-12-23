\name{agri_effect_plot}
\alias{agri_effect_plot}
\title{Effect and contrast figures}
\usage{
agri_effect_plot(data, label = "target", reference = NULL,
  interval_label, estimate_unit = NULL, family = NULL, letters = NULL)
}
\arguments{
\item{data}{Stored data frame or editorial object with estimate, lower and upper.}
\item{label}{Column identifying targets.}
\item{reference}{Optional null reference on the estimand scale.}
\item{interval_label}{Required description of interval type and confidence level.}
\item{estimate_unit}{Optional estimand unit.}
\item{family}{Optional column defining separate display panels.}
\item{letters}{Optional column with already computed letters.}
}
\description{Forest display of stored intervals. Does not infer significance from interval overlap, or mix families. Explicit interval description is required.}
\value{An editable ggplot object. No inference is recalculated.}
\examples{
d <- data.frame(target = c("A", "B"), estimate = c(.4,.6),
  lower = c(.3,.5), upper = c(.5,.7))
agri_effect_plot(d, reference = .5, interval_label = "Illustrative intervals")
}
