# Bootstrap stability of within-block rankings

Bootstrap stability of within-block rankings.

## Usage

``` r
agri_rankings_bootstrap(x,
  B = 1999L, level = .95, seed = 1, parallel = FALSE,
  min_valid = .8, keep_replicates = FALSE)
```

## Arguments

- x:

  An agri_rankings object.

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

Resamples whole independent ranking blocks. Pairwise shares include half
credit for ties and condition on joint observation. Pairs with fewer
than two co-observed blocks are omitted and counted. If any eligible
pair disappears, the joint replicate fails. Complete designs also return
mean-rank uncertainty and descriptive bootstrap first-place frequencies
(ties split). Rank quantiles are descriptive stability ranges, not
calibrated confidence sets. No global rank for incomplete layouts.

## Value

A list containing a table, replicate diagnostics, sampling scope, and
optionally the full replicate matrix.

## Examples

``` r
d <- expand.grid(block=1:6,item=c("A","B","C"))
d$y <- d$block+match(d$item,c("A","B","C"))
x <- agri_rankings(y~item,d,block="block",worth=FALSE)
agri_rankings_bootstrap(x,B=19)
#> $table
#>   item other                         target blocks estimate SE bias lower upper
#> 1    A     B pairwise win share (half ties)      6        0  0    0     0     0
#> 2    A     C pairwise win share (half ties)      6        0  0    0     0     0
#> 3    B     C pairwise win share (half ties)      6        0  0    0     0     0
#> 4    A  <NA>         mean within-block rank      6        3  0    0     3     3
#> 5    B  <NA>         mean within-block rank      6        2  0    0     2     2
#> 6    C  <NA>         mean within-block rank      6        1  0    0     1     1
#>   ci_level            ci_method B_requested B_valid
#> 1     0.95 pointwise percentile          19      19
#> 2     0.95 pointwise percentile          19      19
#> 3     0.95 pointwise percentile          19      19
#> 4     0.95 pointwise percentile          19      19
#> 5     0.95 pointwise percentile          19      19
#> 6     0.95 pointwise percentile          19      19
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
#> [1] "independent sampled ranking blocks; pairwise comparisons conditional on co-occurrence"
#> 
#> $inference_status
#> [1] "exploratory; design-specific calibration pending"
#> 
#> $omitted_pairs
#> [1] 0
#> 
#> $stability
#>   item mean_boot_rank first_share rank_lower rank_upper
#> 1    A              3           0          3          3
#> 2    B              2           0          2          2
#> 3    C              1           1          1          1
#> 
```
