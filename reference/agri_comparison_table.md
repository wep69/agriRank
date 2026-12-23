# Editorial contrasts and directional letters

Preserves the original comparison family and long numerical table. Uses
the verified directional letters from the supplied object, with no
additional grouping or multiplicity adjustment.

## Usage

``` r
agri_comparison_table(x, layout = c("long", "wide"), digits = 2L,
  decimal_mark = ".", p_digits = 3L, response_unit = NULL)
```

## Arguments

- x:

  Stored contrast data frame or directional CLD object.

- layout:

  Long or wide display; wide requires a factorial CLD.

- digits:

  Decimal places for ordinary numeric columns.

- decimal_mark:

  Decimal separator, dot or comma.

- p_digits:

  Decimal places for p-values.

- response_unit:

  Optional raw response unit, recorded separately from the test
  estimand.

## Value

An agri_publication_table list with raw, display, and metadata; no
inference is recalculated.

## Examples

``` r
agri_comparison_table(data.frame(group1="A", group2="B",
  p_value=.02, p_adjusted=.04, adjustment="holm"))
#> $raw
#>   group1 group2 p_value p_adjusted adjustment
#> 1      A      B    0.02       0.04       holm
#> 
#> $display
#>   group1 group2 p_value p_adjusted adjustment
#> 1      A      B   0.020      0.040       holm
#> 
#> $metadata
#> $metadata$caption
#> [1] "Treatment comparisons and contrasts"
#> 
#> $metadata$units
#> NULL
#> 
#> $metadata$column_labels
#>       group1       group2      p_value   p_adjusted   adjustment 
#>     "group1"     "group2"    "p_value" "p_adjusted" "adjustment" 
#> 
#> $metadata$notes
#> [1] "Adjusted and unadjusted p-values are distinct. No additional multiplicity adjustment or grouping is computed."
#> [2] "Missing test results are not evidence of no difference."                                                      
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
#> [1] "p_value"    "p_adjusted"
#> 
#> $metadata$context
#> $metadata$context$response_unit
#> NULL
#> 
#> $metadata$context$adjustment
#> NULL
#> 
#> $metadata$context$interval_scope
#> NULL
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_publication_table"
```
