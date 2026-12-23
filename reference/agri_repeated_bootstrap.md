# Subject bootstrap for complete repeated measurements

Subject bootstrap for complete repeated measurements.

## Usage

``` r
agri_repeated_bootstrap(data, response, subject, time, between = NULL,
  B = 1999L, level = .95, seed = 1, parallel = FALSE,
  min_valid = .8, keep_replicates = FALSE)
```

## Arguments

- data:

  Long data frame.

- response:

  Numeric response column name.

- subject:

  Globally unique subject identifier column.

- time:

  Occasion column name.

- between:

  Optional fixed between-subject group columns.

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

Resamples whole trajectories within between-subject groups. Requires
unique subject IDs across groups, common occasions and independent
subjects. Relative marginal effects compare all group-occasion cells.
Incomplete data require the specialized incomplete wild engine under its
own assumptions. No adjustment for outer blocks or spatial dependence.

## Value

A list containing a table, replicate diagnostics, sampling scope, and
optionally the full replicate matrix.

## Examples

``` r
d <- expand.grid(subject=1:8,time=1:3)
d$group <- ifelse(d$subject<=4,"A","B")
d$y <- d$subject+d$time
agri_repeated_bootstrap(d,"y","subject","time","group",B=19)
#> $table
#>    group time                            estimand  estimate          SE
#> 1      A    1 equal-cell relative marginal effect 0.1510417 0.027797759
#> 5      B    1 equal-cell relative marginal effect 0.6250000 0.028627137
#> 9      A    2 equal-cell relative marginal effect 0.2552083 0.007461983
#> 13     B    2 equal-cell relative marginal effect 0.7447917 0.007461983
#> 17     A    3 equal-cell relative marginal effect 0.3750000 0.023887513
#> 21     B    3 equal-cell relative marginal effect 0.8489583 0.017383940
#>             bias      lower     upper ci_level            ci_method B_requested
#> 1  -0.0285087719 0.08333333 0.1614583     0.95 pointwise percentile          19
#> 5  -0.0213815789 0.54296875 0.6486979     0.95 pointwise percentile          19
#> 9  -0.0002741228 0.25000000 0.2708333     0.95 pointwise percentile          19
#> 13  0.0002741228 0.72916667 0.7500000     0.95 pointwise percentile          19
#> 17  0.0282346491 0.36354167 0.4375000     0.95 pointwise percentile          19
#> 21  0.0216557018 0.84895833 0.8986979     0.95 pointwise percentile          19
#>    B_valid
#> 1       19
#> 5       19
#> 9       19
#> 13      19
#> 17      19
#> 21      19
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
#> [1] "independent subjects within fixed between-subject groups; complete trajectories"
#> 
#> $inference_status
#> [1] "exploratory; design-specific calibration pending"
#> 
```
