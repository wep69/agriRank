\name{agri_publication_table}
\alias{agri_publication_table}
\title{Preserve numerical results in an editorial table}
\usage{
agri_publication_table(data, caption = "", units = NULL, notes = character(),
  digits = 2L, decimal_mark = ".", p_digits = 3L,
  p_columns = intersect(c("p_value", "p_adjusted", "p.value",
    "p_boot", "p_asymptotic"), names(data)), metadata = list())
}
\arguments{
\item{data}{Data frame of original results.}
\item{caption}{Table caption.}
\item{units}{Named character vector of column units.}
\item{notes}{Explanatory notes.}
\item{digits}{Decimal places for ordinary numeric columns.}
\item{decimal_mark}{Decimal separator, dot or comma.}
\item{p_digits}{Decimal places and reporting threshold for p-values.}
\item{p_columns}{Explicit p-value column names.}
\item{metadata}{Additional context, including estimand and method.}
}
\description{Separates original numeric values from formatted display strings. Does not recalculate statistical tests or round the raw data.}
\value{An agri_publication_table list with raw, display, and metadata; no inference is recalculated.}
\examples{
agri_publication_table(data.frame(estimate = 1.2345, p_value = 0.0004))
}
