# Export publication tables

Exports an editable table and an exact RDS companion. CSV writes raw
data, display CSV and notes. Excel separates raw, display and notes.
DOCX uses officer and flextable. LaTeX is a UTF-8 fragment requiring a
Unicode engine for Greek text. CSV text should be imported as data, not
evaluated as spreadsheet formulas.

## Usage

``` r
agri_export_table(x, file, overwrite = FALSE)
```

## Arguments

- x:

  An agri_publication_table object.

- file:

  Existing directory and path ending in csv, html, tex, xlsx or docx.

- overwrite:

  Allow replacing outputs and companions.

## Value

Named character vector of paths, returned invisibly. No inference is
recalculated.

## Examples

``` r
x <- agri_publication_table(data.frame(treatment = c("A", "B"), median = c(4, 5)))
file <- tempfile(fileext = ".html")
agri_export_table(x, file)
```
