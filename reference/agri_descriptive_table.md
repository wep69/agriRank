# Observed descriptive statistics by experimental group

Reports mean, SD, median, quartiles, range, observed rows, nonfinite
rows and optional distinct observed units. No model adjustment or
imputation is performed. Only observed groups are summarized.

## Usage

``` r
agri_descriptive_table(data, response, by = character(), unit = NULL,
  response_unit = NULL, digits = 2L, decimal_mark = ".")
```

## Arguments

- data:

  Data frame of observations.

- response:

  Numeric response column name.

- by:

  Grouping column names.

- unit:

  Optional columns jointly identifying an experimental unit.

- response_unit:

  Optional response measurement unit.

- digits:

  Decimal places for ordinary numeric columns.

- decimal_mark:

  Decimal separator, dot or comma.

## Value

An agri_publication_table list with raw, display, and metadata; no
inference is recalculated.

## Examples

``` r
d <- data.frame(trt = rep(c("A", "B"), each = 3), y = c(1,2,NA,4,5,6))
agri_descriptive_table(d, "y", "trt", response_unit = "kg")
#> $raw
#>   trt n_rows n_observed n_nonfinite n_units_observed mean        sd median   q1
#> 1   A      3          2           1               NA  1.5 0.7071068    1.5 1.25
#> 2   B      3          3           0               NA  5.0 1.0000000    5.0 4.50
#>     q3 min max
#> 1 1.75   1   2
#> 2 5.50   4   6
#> 
#> $display
#>   trt n_rows n_observed n_nonfinite n_units_observed mean   sd median   q1   q3
#> 1   A      3          2           1               NA 1.50 0.71   1.50 1.25 1.75
#> 2   B      3          3           0               NA 5.00 1.00   5.00 4.50 5.50
#>    min  max
#> 1 1.00 2.00
#> 2 4.00 6.00
#> 
#> $metadata
#> $metadata$caption
#> [1] "Observed descriptive statistics: y"
#> 
#> $metadata$units
#>   mean     sd median     q1     q3    min    max 
#>   "kg"   "kg"   "kg"   "kg"   "kg"   "kg"   "kg" 
#> 
#> $metadata$column_labels
#>                trt             n_rows         n_observed        n_nonfinite 
#>              "trt"           "n_rows"       "n_observed"      "n_nonfinite" 
#>   n_units_observed               mean                 sd             median 
#> "n_units_observed"        "mean (kg)"          "sd (kg)"      "median (kg)" 
#>                 q1                 q3                min                max 
#>          "q1 (kg)"          "q3 (kg)"         "min (kg)"         "max (kg)" 
#> 
#> $metadata$notes
#> [1] "Counts refer to rows; distinct observed units are counted only when identifiers are supplied."                                                                            
#> [2] "Only observed groups are summarized. Non-finite responses are counted and excluded from summaries. SD is undefined for fewer than two observations; quartiles use type 7."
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
#> character(0)
#> 
#> $metadata$context
#> $metadata$context$response
#> [1] "y"
#> 
#> $metadata$context$by
#> [1] "trt"
#> 
#> $metadata$context$unit
#> NULL
#> 
#> $metadata$context$estimand
#> [1] "observed descriptive statistics; not model-adjusted"
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_publication_table"
```
