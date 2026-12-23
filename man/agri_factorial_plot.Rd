\name{agri_factorial_plot}
\alias{agri_factorial_plot}
\title{Factorial interaction figures}
\usage{
agri_factorial_plot(x, response_unit = NULL,
  letters = c("all", "first", "second", "third", "none"), connect = FALSE)
}
\arguments{
\item{x}{A previously computed agri_factorial_cld.}
\item{response_unit}{Optional response unit.}
\item{letters}{Which directional alphabet to display, or none.}
\item{connect}{Connect descriptive medians within the second factor.}
}
\description{Shows observations and median/interquartile summaries, with conditional lowercase, uppercase and Greek letters from the same stored result as the table. Third factor uses fixed-scale panels; no new comparisons.}
\value{An editable ggplot object. No inference is recalculated.}
\examples{
\dontrun{
# cld is a previously computed agri_factorial_cld
agri_factorial_plot(cld, letters = "all")
}
}
