# Joint bootstrap of multivariate rank effects

Joint bootstrap of multivariate rank effects.

## Usage

``` r
agri_multivariate_bootstrap(data, responses, factors, block = NULL, simultaneous = FALSE,
  B = 1999L, level = .95, seed = 1, parallel = FALSE,
  min_valid = .8, keep_replicates = FALSE)
```

## Arguments

- data:

  Wide data frame; one row per independent unit or block-treatment
  combination.

- responses:

  At least two response column names.

- factors:

  Fixed treatment factor column names.

- block:

  Optional complete independent block identifier.

- simultaneous:

  Use simultaneous centered fixed-scale intervals across all targets.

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

All responses use the same source indices. Independent treatment cells
or independent complete blocks only. Requires complete numeric responses
and treatment grid. Returns covariance across all response-cell targets
and optional simultaneous centered fixed-scale maximum-deviation
intervals. Not a MANOVA omnibus test; no subject, spatial or nested
adjustments.

## Value

A list containing a table, replicate diagnostics, sampling scope, and
optionally the full replicate matrix.

## Examples

``` r
d <- expand.grid(block=1:6,trt=c("A","B"))
d$y <- seq_len(nrow(d)); d$z <- 2*d$y
agri_multivariate_bootstrap(d,c("y","z"),"trt",block="block",B=19)
#> $table
#>    trt response_name                            estimand estimate SE bias lower
#> 1    A             y equal-cell relative marginal effect     0.25  0    0  0.25
#> 7    B             y equal-cell relative marginal effect     0.75  0    0  0.75
#> 11   A             z equal-cell relative marginal effect     0.25  0    0  0.25
#> 71   B             z equal-cell relative marginal effect     0.75  0    0  0.75
#>    upper ci_level            ci_method B_requested B_valid
#> 1   0.25     0.95 pointwise percentile          19      19
#> 7   0.75     0.95 pointwise percentile          19      19
#> 11  0.25     0.95 pointwise percentile          19      19
#> 71  0.75     0.95 pointwise percentile          19      19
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
#> [1] "independent complete blocks; joint response vectors"
#> 
#> $inference_status
#> [1] "exploratory; design-specific calibration pending"
#> 
#> $covariance
#>      [,1] [,2] [,3] [,4]
#> [1,]    0    0    0    0
#> [2,]    0    0    0    0
#> [3,]    0    0    0    0
#> [4,]    0    0    0    0
#> 
```
