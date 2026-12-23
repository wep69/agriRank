# Editorial bootstrap intervals and diagnostics

Preserves original interval data and reports requested, valid and failed
replications from stored metadata. Does not infer statistical validity
from computational success.

## Usage

``` r
agri_bootstrap_table(x, what = c("intervals", "summary", "replications"),
  digits = 3L, decimal_mark = ".")
```

## Arguments

- x:

  Stored bootstrap data frame or list with table and bootstrap summary.

- what:

  Intervals, replication summary or available individual ledger.

- digits:

  Decimal places for ordinary numeric columns.

- decimal_mark:

  Decimal separator, dot or comma.

## Value

An agri_publication_table list with raw, display, and metadata; no
inference is recalculated.

## Examples

``` r
d <- data.frame(estimate=2, lower=1, upper=3, B_requested=999, B_valid=990)
agri_bootstrap_table(d, "summary")
#> $raw
#>   B_requested B_valid B_failed valid_fraction
#> 1         999     990        9       0.990991
#> 
#> $display
#>   B_requested B_valid B_failed valid_fraction
#> 1         999     990        9          0.991
#> 
#> $metadata
#> $metadata$caption
#> [1] "Bootstrap: summary"
#> 
#> $metadata$units
#> NULL
#> 
#> $metadata$column_labels
#>      B_requested          B_valid         B_failed   valid_fraction 
#>    "B_requested"        "B_valid"       "B_failed" "valid_fraction" 
#> 
#> $metadata$notes
#> [1] "Replicate counts describe computational success, not inferential validity."                                                                     
#> [2] "Intervals may be exploratory; preserve the stated resampling unit, estimand, level and multiplicity. No new intervals or p-values are computed."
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
#> character(0)
#> 
#> $metadata$context
#> $metadata$context$method
#> NULL
#> 
#> $metadata$context$level
#> NULL
#> 
#> $metadata$context$band
#> NULL
#> 
#> $metadata$context$scope
#> NULL
#> 
#> $metadata$context$seed
#> NULL
#> 
#> $metadata$context$bootstrap_summary
#>   B_requested B_valid
#> 1         999     990
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_publication_table"
```
