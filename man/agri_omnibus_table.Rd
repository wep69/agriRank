\name{agri_omnibus_table}
\alias{agri_omnibus_table}
\title{Editorial omnibus experimental tests}
\usage{
agri_omnibus_table(x, digits = 3L, decimal_mark = ".", p_digits = 3L)
}
\arguments{
\item{x}{Supported rank, multivariate or ANCOVA fit with stored omnibus table.}
\item{digits}{Decimal places for ordinary numeric columns.}
\item{decimal_mark}{Decimal separator, dot or comma.}
\item{p_digits}{Decimal places for p-values.}
}
\description{Uses stored omnibus statistics and retains all native columns. Adds metadata when available; does not recompute tests or assume a common test distribution.}
\value{An agri_publication_table list with raw, display, and metadata; no inference is recalculated.}
\examples{
d <- data.frame(trt = rep(c("A","B"), each = 4), y = 1:8)
f <- np_crd(y ~ trt, d)
agri_omnibus_table(f)
}
