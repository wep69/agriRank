# Bootstrap finite-difference derivatives using paired predictions from the same refit

Bootstrap finite-difference derivatives using paired predictions from
the same refit. Boundary differences are one-sided. Not a derivative of
an integer decision curve. Smoothing bias and cluster validity require
calibration.

## Usage

``` r
agri_np_derivative_bootstrap(object, predictor = NULL, n = 100L,
 fixed = list(), h = NULL, B = 1999L, level = .95, seed = 1,
 cluster = NULL, simultaneous = TRUE, parallel = FALSE,
 min_valid = .8, keep_replicates = FALSE)
```

## Arguments

- object:

  Continuous agri_np_reg_fit.

- predictor:

  Numeric focal predictor.

- n:

  Grid size.

- fixed:

  Named fixed covariates.

- h:

  Positive finite difference step.

- cluster:

  Independent cluster column; defaults to fitted block.

- simultaneous:

  Use joint maximum-deviation band.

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
d <- data.frame(x=rep(1:8,each=3))
d$y <- 2*d$x + rep(c(-1,0,1),8)
f <- agri_np_regression(y~x,d,method="smoothing_spline")
agri_np_derivative_bootstrap(f,B=19,n=10,simultaneous=FALSE)
#> $table
#>           x derivative     lower    upper        SE         bias
#> 1  1.000000          2 0.9146312 2.851145 0.4955778 -0.052081177
#> 2  1.777778          2 1.6979362 2.418735 0.2048432 -0.007300691
#> 3  2.555556          2 1.4641499 3.201583 0.5280502  0.021303945
#> 4  3.333333          2 0.2939154 2.308108 0.5626852 -0.181471908
#> 5  4.111111          2 1.3128900 2.542842 0.3379556 -0.003035806
#> 6  4.888889          2 1.8636432 3.072686 0.3595378  0.133979175
#> 7  5.666667          2 0.9969046 3.043289 0.5334891  0.024607147
#> 8  6.444444          2 1.1949708 2.420364 0.3200904 -0.091844286
#> 9  7.222222          2 0.7957926 2.968106 0.5489512 -0.108120519
#> 10 8.000000          2 0.4025227 3.452311 0.7695327 -0.102515063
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
#> $method
#> [1] "pointwise finite-difference interval"
#> 
#> $step
#> [1] 0.007
#> 
#> $inference_status
#> [1] "exploratory; conditional on fitted smoother and fixed grid"
#> 
```
