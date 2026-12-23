# Candidate set for agronomic, economic or integer optima by simultaneous band inversion on a fixed feasible grid

Candidate set for agronomic, economic or integer optima by simultaneous
band inversion on a fixed feasible grid. A maximum of predicted response
minus known linear cost is used for economic utility, without assuming
concavity. Bootstrap frequencies split ties and are not confidence
probabilities. Coverage is conditional on valid bands and excludes
off-grid decisions.

## Usage

``` r
agri_np_optimum_set(object, newdata, objective = c("max", "min"),
 price_ratio = NULL, cost_predictor = NULL, B = 1999L, level = .95,
 seed = 1, cluster = NULL, parallel = FALSE, min_valid = .8,
 keep_replicates = FALSE)
```

## Arguments

- object:

  Fitted regression.

- newdata:

  Fixed distinct feasible candidate rows, including a joint grid for
  surfaces.

- objective:

  Maximize or minimize utility.

- price_ratio:

  Optional known input/output price ratio.

- cost_predictor:

  Column containing input quantity.

- cluster:

  Independent resampling cluster; defaults to model block.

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
d$y <- 20-(d$x-4)^2+rep(c(-1,0,1),8)
f <- agri_np_regression(y~x,d,method="smoothing_spline")
agri_np_optimum_set(f,data.frame(x=1:8),B=19)
#> $table
#>   x   utility     lower     upper point_optimal candidate bootstrap_frequency
#> 1 1 11.354761  9.482584 13.226938         FALSE     FALSE           0.0000000
#> 2 2 15.783242 14.622420 16.944064         FALSE     FALSE           0.0000000
#> 3 3 18.874944 17.716315 20.033572         FALSE      TRUE           0.1052632
#> 4 4 19.987053 18.941864 21.032243          TRUE      TRUE           0.8947368
#> 5 5 18.987053 17.716173 20.257934         FALSE      TRUE           0.0000000
#> 6 6 15.874944 14.600124 17.149763         FALSE     FALSE           0.0000000
#> 7 7 10.783242  9.623344 11.943140         FALSE     FALSE           0.0000000
#> 8 8  4.354761  2.881108  5.828413         FALSE     FALSE           0.0000000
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
#> $objective
#> [1] "max"
#> 
#> $price_ratio
#> NULL
#> 
#> $level
#> [1] 0.95
#> 
#> $inference_status
#> [1] "Candidate set by simultaneous band inversion on fixed grid; coverage depends on band validity. Frequencies are descriptive."
#> 
```
