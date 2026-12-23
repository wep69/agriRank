# Editorial omnibus experimental tests

Uses stored omnibus statistics and retains all native columns. Adds
metadata when available; does not recompute tests or assume a common
test distribution.

## Usage

``` r
agri_omnibus_table(x, digits = 3L, decimal_mark = ".", p_digits = 3L)
```

## Arguments

- x:

  Supported rank, multivariate or ANCOVA fit with stored omnibus table.

- digits:

  Decimal places for ordinary numeric columns.

- decimal_mark:

  Decimal separator, dot or comma.

- p_digits:

  Decimal places for p-values.

## Value

An agri_publication_table list with raw, display, and metadata; no
inference is recalculated.

## Examples

``` r
d <- data.frame(trt = rep(c("A","B"), each = 4), y = 1:8)
f <- np_crd(y ~ trt, d)
agri_omnibus_table(f)
#> $raw
#>   effect statistic df    p_value
#> 1    trt  5.333333  1 0.02092134
#> 
#> $display
#>   effect statistic    df p_value
#> 1    trt     5.333 1.000   0.021
#> 
#> $metadata
#> $metadata$caption
#> [1] "Omnibus experimental tests"
#> 
#> $metadata$units
#> NULL
#> 
#> $metadata$column_labels
#>      effect   statistic          df     p_value 
#>    "effect" "statistic"        "df"   "p_value" 
#> 
#> $metadata$notes
#> [1] "Native test statistics, degrees of freedom and p-values are retained; not all engines use an F statistic."
#> [2] "Omnibus tests do not identify individual treatment differences."                                          
#> 
#> $metadata$digits
#> [1] 3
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
#> $metadata$context$method
#> [1] "Kruskal-Wallis"
#> 
#> $metadata$context$design
#> [1] "crd"
#> 
#> $metadata$context$response
#> [1] "y"
#> 
#> $metadata$context$estimand
#> [1] "relative_effect"
#> 
#> $metadata$context$missing
#> $response
#> [1] "y"
#> 
#> $n_rows
#> [1] 8
#> 
#> $n_missing
#> [1] 0
#> 
#> $missing_rate
#> [1] 0
#> 
#> $missing_rows
#> integer(0)
#> 
#> $n_expected
#> [1] 8
#> 
#> $n_absent_rows
#> [1] 0
#> 
#> $n_missing_total
#> [1] 0
#> 
#> $missing_rate_total
#> [1] 0
#> 
#> $assumption_note
#> [1] "The missingness mechanism cannot be established from observed data alone. MCAR/MAR/MNAR assumptions require scientific justification and sensitivity analysis."
#> 
#> $by_cell
#>   trt n_rows n_observed n_missing missing_rate
#> 1   A      4          4         0            0
#> 2   B      4          4         0            0
#> 
#> $cell_layout
#> $cell_layout$expected
#> [1] 2
#> 
#> $cell_layout$observed
#> [1] 2
#> 
#> $cell_layout$duplicate
#> [1] TRUE
#> 
#> $cell_layout$levels
#> trt 
#>   2 
#> 
#> $cell_layout$n_cells_without_response
#> [1] 0
#> 
#> 
#> attr(,"class")
#> [1] "agri_missing_report"
#> 
#> $metadata$context$seed
#> [1] 1
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_publication_table"
```
