\name{agri_export_table}
\alias{agri_export_table}
\title{Export publication tables}
\usage{
agri_export_table(x, file, overwrite = FALSE)
}
\arguments{
\item{x}{An agri_publication_table object.}
\item{file}{Existing directory and path ending in csv, html, tex, xlsx or docx.}
\item{overwrite}{Allow replacing outputs and companions.}
}
\description{Exports an editable table and an exact RDS companion. CSV writes raw data, display CSV and notes. Excel separates raw, display and notes. DOCX uses officer and flextable. LaTeX is a UTF-8 fragment requiring a Unicode engine for Greek text. CSV text should be imported as data, not evaluated as spreadsheet formulas.}
\value{Named character vector of paths, returned invisibly. No inference is recalculated.}
\examples{
x <- agri_publication_table(data.frame(treatment = c("A", "B"), median = c(4, 5)))
file <- tempfile(fileext = ".html")
agri_export_table(x, file)
}
