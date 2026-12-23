# Whole-block bootstrap for complete hierarchical factorial trials

Whole-block bootstrap for complete hierarchical factorial trials.

## Usage

``` r
agri_hierarchy_bootstrap(data, response, block, factors,
  B = 1999L, level = .95, seed = 1, parallel = FALSE,
  min_valid = .8, keep_replicates = FALSE)
```

## Arguments

- data:

  Long data frame.

- response:

  One numeric response column name.

- block:

  One independent outer block column name.

- factors:

  Fixed treatment factor column names.

- B:

  Number of replicates (at least two).

- level:

  Confidence level.

- seed:

  Integer seed; NULL only for serial execution.

- parallel:

  Use configured parallel backend.

- min_valid:

  Minimum jointly valid fraction.

- keep_replicates:

  Keep target-by-replicate matrix, including failed draws.

## Details

Complete split-plot, split-split and strip layouts with one observation
per outer block and treatment combination only. User must establish
independent sampled outer blocks. All fixed treatment allocations are
preserved, not independently resampled. Pointwise equal-cell relative
effects; not a randomization test, stratum-specific test or fixed-block
inference. No spatial adjustment.

## Value

A list containing a table, replicate diagnostics, sampling scope, and
optionally the full replicate matrix.

## Examples

``` r
d <- expand.grid(block=1:5, A=1:2, B=1:2)
d$y <- seq_len(nrow(d))
agri_hierarchy_bootstrap(d,"y","block",c("A","B"),B=19)
#> $table
#>    A B                            estimand estimate SE bias lower upper
#> 1  1 1 equal-cell relative marginal effect    0.125  0    0 0.125 0.125
#> 6  2 1 equal-cell relative marginal effect    0.375  0    0 0.375 0.375
#> 11 1 2 equal-cell relative marginal effect    0.625  0    0 0.625 0.625
#> 16 2 2 equal-cell relative marginal effect    0.875  0    0 0.875 0.875
#>    ci_level            ci_method B_requested B_valid
#> 1      0.95 pointwise percentile          19      19
#> 6      0.95 pointwise percentile          19      19
#> 11     0.95 pointwise percentile          19      19
#> 16     0.95 pointwise percentile          19      19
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
#> [1] "population of independent complete outer blocks; all nested treatment allocations preserved"
#> 
#> $inference_status
#> [1] "exploratory; design-specific calibration pending"
#> 
```
