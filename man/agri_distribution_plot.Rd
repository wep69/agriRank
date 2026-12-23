\name{agri_distribution_plot}
\alias{agri_distribution_plot}
\title{Observed distributions}
\usage{
agri_distribution_plot(data, response, group, facet = NULL,
  style = c("box", "violin", "points"), response_unit = NULL, seed = 1L)
}
\arguments{
\item{data}{Observed data frame.}
\item{response}{Numeric response column.}
\item{group}{Categorical treatment column.}
\item{facet}{Optional categorical panel column.}
\item{style}{Boxplot, violin or points.}
\item{response_unit}{Optional response measurement unit.}
\item{seed}{Seed for display jitter.}
}
\description{Shows all finite observations and medians; boxplots show empirical distributions and violins require estimable density. No new inference.}
\value{An editable ggplot object. No inference is recalculated.}
\examples{
agri_distribution_plot(iris, "Sepal.Length", "Species", response_unit = "cm")
}
