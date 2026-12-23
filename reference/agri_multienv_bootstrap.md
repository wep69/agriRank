# Equal-environment relative-effect bootstrap

Equal-environment relative-effect bootstrap.

## Usage

``` r
agri_multienv_bootstrap(data, response, environment, block, factors,
  scope = c("observed", "population"), B = 1999L, level = .95, seed = 1, parallel = FALSE,
  min_valid = .8, keep_replicates = FALSE)
```

## Arguments

- data:

  Long data frame.

- response:

  Numeric response column name.

- environment:

  Environment column name.

- block:

  Block column name, nested within environment.

- factors:

  Treatment factor column names.

- scope:

  Observed environments or population of independent environments.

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

Observed scope resamples complete independent blocks separately within
fixed environments. Population scope resamples entire independent
environment estimates, without a second resampling level; requires
representative exchangeable environments with comparable sampling
protocols. The estimand is the equal-weight average of
within-environment relative effects, not a pooled rank or mixed-model
genotype by environment interaction. No spatial adjustment.

## Value

A list containing a table, replicate diagnostics, sampling scope, and
optionally the full replicate matrix.

## Examples

``` r
d <- expand.grid(env=1:3,block=1:4,trt=c("A","B"))
d$y <- d$env+d$block+as.numeric(d$trt)
agri_multienv_bootstrap(d,"y","env","block","trt",B=19)
#> $table
#>    trt                                                 estimand estimate
#> 1    A mean of environment-specific equal-cell relative effects 0.390625
#> 13   B mean of environment-specific equal-cell relative effects 0.609375
#>         SE        bias     lower     upper ci_level            ci_method
#> 1  0.01869 -0.04632675 0.3200521 0.3726563     0.95 pointwise percentile
#> 13 0.01869  0.04632675 0.6273438 0.6799479     0.95 pointwise percentile
#>    B_requested B_valid
#> 1           19      19
#> 13          19      19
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
#> [1] "fixed observed environments; independent complete blocks within environment; equal environment weight"
#> 
#> $inference_status
#> [1] "exploratory; design-specific calibration pending"
#> 
#> $environment_effects
#>    trt        1        2        3
#> 1    A 0.390625 0.390625 0.390625
#> 13   B 0.609375 0.609375 0.609375
#> 
#> $environment_labels
#>   env
#> 1   1
#> 2   2
#> 3   3
#> 
```
