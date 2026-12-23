\name{agri_comparison_table}
\alias{agri_comparison_table}
\title{Editorial contrasts and directional letters}
\usage{
agri_comparison_table(x, layout = c("long", "wide"), digits = 2L,
  decimal_mark = ".", p_digits = 3L, response_unit = NULL)
}
\arguments{
\item{x}{Stored contrast data frame or directional CLD object.}
\item{layout}{Long or wide display; wide requires a factorial CLD.}
\item{digits}{Decimal places for ordinary numeric columns.}
\item{decimal_mark}{Decimal separator, dot or comma.}
\item{p_digits}{Decimal places for p-values.}
\item{response_unit}{Optional raw response unit, recorded separately from the test estimand.}
}
\description{Preserves the original comparison family and long numerical table. Uses the verified directional letters from the supplied object, with no additional grouping or multiplicity adjustment.}
\value{An agri_publication_table list with raw, display, and metadata; no inference is recalculated.}
\examples{
agri_comparison_table(data.frame(group1="A", group2="B",
  p_value=.02, p_adjusted=.04, adjustment="holm"))
}
