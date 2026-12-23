# Editorial regression summaries

Formats existing coefficients, curves, predictions, diagnostics or
optima, without initiating resampling. For components not stored in the
fit, supply an explicit result.

## Usage

``` r
agri_regression_table(x, what = c("metrics", "predictions",
  "coefficients", "curve", "optimum", "diagnostics"), result = NULL,
  digits = 3L, decimal_mark = ".", response_unit = NULL,
  predictor_unit = NULL)
```

## Arguments

- x:

  Stored nonparametric, dose-growth or plateau regression fit.

- what:

  Requested component.

- result:

  Optional previously computed data frame, for example an optimum or
  diagnostic table.

- digits:

  Decimal places for ordinary numeric columns.

- decimal_mark:

  Decimal separator, dot or comma.

- response_unit:

  Response unit, for metadata.

- predictor_unit:

  Predictor unit, for metadata.

## Value

An agri_publication_table list with raw, display, and metadata; no
inference is recalculated.

## Examples

``` r
d <- data.frame(dose = rep(1:6, each=2), y = rep(c(2,4,6,8,8,8), each=2))
f <- agri_np_plateau(y ~ dose, d)
agri_regression_table(f, "coefficients")
#> $raw
#>          term estimate
#> 1  breakpoint        4
#> 2     plateau        8
#> 3 coefficient        2
#> 
#> $display
#>          term estimate
#> 1  breakpoint    4.000
#> 2     plateau    8.000
#> 3 coefficient    2.000
#> 
#> $metadata
#> $metadata$caption
#> [1] "Regression: coefficients"
#> 
#> $metadata$units
#> NULL
#> 
#> $metadata$column_labels
#>       term   estimate 
#>     "term" "estimate" 
#> 
#> $metadata$notes
#> [1] "Stored results only; no model selection, bootstrap or confidence interval is recalculated."                      
#> [2] "Parameter units depend on the model; response/predictor units are not assigned indiscriminately to coefficients."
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
#> $metadata$context$what
#> [1] "coefficients"
#> 
#> $metadata$context$response_unit
#> NULL
#> 
#> $metadata$context$predictor_unit
#> NULL
#> 
#> $metadata$context$method
#> [1] "linear_plateau"
#> 
#> $metadata$context$interpretation
#> [1] "Exploratory; independent plots and fixed observed dose design."
#> 
#> $metadata$context$bootstrap
#> NULL
#> 
#> $metadata$context$ci_level
#> NULL
#> 
#> $metadata$context$ci_method
#> NULL
#> 
#> $metadata$context$result_interval
#> $metadata$context$result_interval$method
#> NULL
#> 
#> $metadata$context$result_interval$level
#> NULL
#> 
#> $metadata$context$result_interval$band
#> NULL
#> 
#> $metadata$context$result_interval$summary
#> NULL
#> 
#> 
#> 
#> 
#> attr(,"class")
#> [1] "agri_publication_table"
```
