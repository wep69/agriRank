\name{agri_descriptive_table}
\alias{agri_descriptive_table}
\title{Observed descriptive statistics by experimental group}
\usage{
agri_descriptive_table(data, response, by = character(), unit = NULL,
  response_unit = NULL, digits = 2L, decimal_mark = ".")
}
\arguments{
\item{data}{Data frame of observations.}
\item{response}{Numeric response column name.}
\item{by}{Grouping column names.}
\item{unit}{Optional columns jointly identifying an experimental unit.}
\item{response_unit}{Optional response measurement unit.}
\item{digits}{Decimal places for ordinary numeric columns.}
\item{decimal_mark}{Decimal separator, dot or comma.}
}
\description{Reports mean, SD, median, quartiles, range, observed rows, nonfinite rows and optional distinct observed units. No model adjustment or imputation is performed. Only observed groups are summarized.}
\value{An agri_publication_table list with raw, display, and metadata; no inference is recalculated.}
\examples{
d <- data.frame(trt = rep(c("A", "B"), each = 3), y = c(1,2,NA,4,5,6))
agri_descriptive_table(d, "y", "trt", response_unit = "kg")
}
