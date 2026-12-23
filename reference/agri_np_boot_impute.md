# Bootstrap followed by multiple imputation of incomplete independent observations

Bootstrap followed by multiple imputation of incomplete independent
observations. Every replicate re-imputes then pools predictions on a
common grid. No cluster, weight, MAR verification or MNAR model is
implemented. Calibration is needed; increase m to assess Monte Carlo
sensitivity.

## Usage

``` r
agri_np_boot_impute(formula, data, newdata, method = "gam", m = 5L,
 mice_method = "pmm", B = 999L, level = .95, seed = 1,
 parallel = FALSE, min_valid = .8, keep_replicates = FALSE)
```

## Arguments

- formula:

  Regression formula.

- data:

  Incomplete independent rows only.

- newdata:

  Fixed prediction grid.

- method:

  Regression engine.

- m:

  Number of imputations per resample.

- mice_method:

  MICE imputation method.

- B:

  Number of bootstrap replicates.

- level:

  Pointwise or simultaneous confidence level.

- seed:

  Random seed.

- parallel:

  Use the shared parallel executor.

- min_valid:

  Minimum valid replicate proportion.

- keep_replicates:

  Retain target-by-replicate matrix.

## Value

A list with a table of estimates and uncertainty, a replicate ledger and
method metadata.

## Examples

``` r
# \donttest{
if (requireNamespace("mice", quietly=TRUE)) {
 set.seed(1)
 d <- data.frame(x = seq(0, 10, length.out = 24))
 d$y <- 2 + 0.5 * d$x + sin(d$x) + rnorm(24, sd = 0.2)
 d$y[c(2, 10)] <- NA
 agri_np_boot_impute(y ~ x, d, data.frame(x = 2:7),
   method = "smoothing_spline", m = 3, B = 19)
}
#> $table
#>   x estimate        SE        bias    lower    upper ci_level
#> 1 2 3.887262 0.1357150 -0.02601199 3.612355 4.081444     0.95
#> 2 3 3.747068 0.1326461  0.02508931 3.545680 3.989085     0.95
#> 3 4 3.513749 0.1672410  0.13839819 3.513130 4.021610     0.95
#> 4 5 3.620211 0.2529271 -0.03187907 3.375341 4.159002     0.95
#> 5 6 4.679082 0.1701677  0.13428223 4.396504 5.021545     0.95
#> 6 7 6.177078 0.1162137  0.02711510 6.076454 6.509811     0.95
#>              ci_method B_requested B_valid
#> 1 pointwise percentile          19      19
#> 2 pointwise percentile          19      19
#> 3 pointwise percentile          19      19
#> 4 pointwise percentile          19      19
#> 5 pointwise percentile          19      19
#> 6 pointwise percentile          19      19
#> 
#> $diagnostics
#>    replicate status reason warnings
#> 1          1  valid                
#> 2          2  valid                
#> 3          3  valid                
#> 4          4  valid                
#> 5          5  valid                
#> 6          6  valid                
#> 7          7  valid                
#> 8          8  valid                
#> 9          9  valid                
#> 10        10  valid                
#> 11        11  valid                
#> 12        12  valid                
#> 13        13  valid                
#> 14        14  valid                
#> 15        15  valid                
#> 16        16  valid                
#> 17        17  valid                
#> 18        18  valid                
#> 19        19  valid                
#> 
#> $bootstrap_summary
#> $bootstrap_summary$B_requested
#> [1] 19
#> 
#> $bootstrap_summary$B_valid
#> [1] 19
#> 
#> $bootstrap_summary$valid_fraction
#> [1] 1
#> 
#> $bootstrap_summary$warnings
#> [1] 0
#> 
#> $bootstrap_summary$failures_by_stage
#> < table of extent 0 >
#> 
#> $bootstrap_summary$convergence
#> [1] "explicit engine flags checked where available; finite target alone is not certification"
#> 
#> 
#> $sampling_scope
#> [1] "independent rows only; resample incomplete data before imputation"
#> 
#> $inference_status
#> [1] "Exploratory percentile intervals; assumes independent rows and adequate imputation model (e.g. MAR); finite-m variability included. Not for blocks, repeated measures or MNAR."
#> 
#> $m
#> [1] 3
#> 
#> $missing
#> y x 
#> 2 0 
#> 
# }
```
