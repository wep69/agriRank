\name{agri_bootstrap_table}
\alias{agri_bootstrap_table}
\title{Editorial bootstrap intervals and diagnostics}
\usage{
agri_bootstrap_table(x, what = c("intervals", "summary", "replications"),
  digits = 3L, decimal_mark = ".")
}
\arguments{
\item{x}{Stored bootstrap data frame or list with table and bootstrap summary.}
\item{what}{Intervals, replication summary or available individual ledger.}
\item{digits}{Decimal places for ordinary numeric columns.}
\item{decimal_mark}{Decimal separator, dot or comma.}
}
\description{Preserves original interval data and reports requested, valid and failed replications from stored metadata. Does not infer statistical validity from computational success.}
\value{An agri_publication_table list with raw, display, and metadata; no inference is recalculated.}
\examples{
d <- data.frame(estimate=2, lower=1, upper=3, B_requested=999, B_valid=990)
agri_bootstrap_table(d, "summary")
}
