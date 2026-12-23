# Bootstrap cumulative germination or emergence at common inspections

Bootstrap cumulative germination or emergence at common inspections.
Requires complete contiguous intervals and a terminal right-censored
count (possibly zero) for every independent unit. Counts are pooled
within treatment. No extrapolation beyond observed inspections, Turnbull
inference, or paired-block adjustment.

## Usage

``` r
agri_tte_bootstrap(data, count, start, end, unit, by = NULL,
 B = 1999L, level = .95, seed = 1, parallel = FALSE,
 min_valid = .8, keep_replicates = FALSE)
```

## Arguments

- data:

  Grouped interval-count data.

- count,start,end,unit:

  Column names for counts, interval endpoints and independent
  experimental unit.

- by:

  Optional treatment column; units must be independent within groups.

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
d <- data.frame(u=rep(1:3,each=3),s=rep(c(0,2,4),3),
 e=rep(c(2,4,Inf),3),n=c(2,3,1,1,4,1,2,2,2))
agri_tte_bootstrap(d,"n","s","e","u",B=19)
#> $table
#>   group time  estimate         SE         bias     lower     upper ci_level
#> 1   all    2 0.2777778 0.04496126  0.005847953 0.2222222 0.3333333     0.95
#> 2   all    4 0.7777778 0.06023203 -0.011695906 0.6666667 0.8333333     0.95
#>              ci_method B_requested B_valid
#> 1 pointwise percentile          19      19
#> 2 pointwise percentile          19      19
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
#> [1] "independent units within treatment; observed cumulative event fraction by inspection"
#> 
#> $inference_status
#> [1] "exploratory; design-specific calibration pending"
#> 
#> $estimand
#> [1] "Count-weighted cumulative incidence at observed inspections; final censoring is not proof of permanent nonresponse."
#> 
```
