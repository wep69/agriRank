# Preserve numerical results in an editorial table

Separates original numeric values from formatted display strings. Does
not recalculate statistical tests or round the raw data.

## Usage

``` r
agri_publication_table(data, caption = "", units = NULL, notes = character(),
  digits = 2L, decimal_mark = ".", p_digits = 3L,
  p_columns = intersect(c("p_value", "p_adjusted", "p.value",
    "p_boot", "p_asymptotic"), names(data)), metadata = list())
```

## Arguments

- data:

  Data frame of original results.

- caption:

  Table caption.

- units:

  Named character vector of column units.

- notes:

  Explanatory notes.

- digits:

  Decimal places for ordinary numeric columns.

- decimal_mark:

  Decimal separator, dot or comma.

- p_digits:

  Decimal places and reporting threshold for p-values.

- p_columns:

  Explicit p-value column names.

- metadata:

  Additional context, including estimand and method.

## Value

An agri_publication_table list with raw, display, and metadata; no
inference is recalculated.

## Examples

``` r
agri_publication_table(data.frame(estimate = 1.2345, p_value = 0.0004))
#> $raw
#>   estimate p_value
#> 1   1.2345   4e-04
#> 
#> $display
#>   estimate p_value
#> 1     1.23  <0.001
#> 
#> $metadata
#> $metadata$caption
#> [1] ""
#> 
#> $metadata$units
#> NULL
#> 
#> $metadata$column_labels
#>   estimate    p_value 
#> "estimate"  "p_value" 
#> 
#> $metadata$notes
#> character(0)
#> 
#> $metadata$digits
#> [1] 2
#> 
#> $metadata$decimal_mark
#> [1] "."
#> 
#> $metadata$p_digits
#> [1] 3
#> 
#> $metadata$p_columns
#> [1] "p_value"
#> 
#> $metadata$context
#> list()
#> 
#> 
#> attr(,"class")
#> [1] "agri_publication_table"
```
