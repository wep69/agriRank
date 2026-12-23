# Joint bootstrap for directional simple factorial contrasts

Builds all simple pairwise contrasts across selected directions,
conditional on all other treatment factors. Uses one shared resampling
matrix.

## Usage

``` r
agri_factorial_bootstrap(x, factors = NULL,
  estimand = c("unweighted", "weighted"),
  scope = c("global", "direction", "stratum"), B = 1999L,
  level = .95, seed = 1, parallel = FALSE, min_valid = .8,
  keep_replicates = FALSE)
```

## Arguments

- x:

  Fit with relative effects for a complete categorical factorial and
  independent units or complete unreplicated blocks.

- factors:

  Directions to compare; defaults to all treatment factors.

- estimand:

  Equal-cell-weighted or observation-weighted pooled empirical relative
  effect.

- scope:

  Simultaneous family: all contrasts, within comparison direction, or
  within direction and conditioning stratum.

- B:

  Number of replicates.

- level:

  Confidence level.

- seed:

  Integer random seed.

- parallel:

  Use the configured future plan.

- min_valid:

  Minimum jointly valid fraction.

- keep_replicates:

  Keep the replicate matrix.

## Details

Exploratory fixed-scale centered maximum-statistic inference. Does not
test the omnibus interaction or substitute for ART-C, and does not
guarantee familywise error control before calibration. The selected
scope defines each family; only global scope targets all requested
contrasts jointly. A zero-SE contrast prevents inference rather than
silently omitting it.

## Value

Data frame with pair, direction, conditioning stratum, estimates,
intervals, family identifiers, p-values and diagnostics attributes.

## Examples

``` r
d <- expand.grid(A=c("a","b"), B=c("low","high"), rep=1:6)
d$y <- seq_len(nrow(d)) / 10 + sin(seq_len(nrow(d)))
if (requireNamespace("ARTool", quietly=TRUE)) {
  f <- agri_rank(agri_design(y ~ A * B, d, "factorial"), "art")
  agri_factorial_bootstrap(f, B=99)
  agri_factorial_bootstrap(f, B=99, scope="direction")
  agri_factorial_bootstrap(f, B=99, factors="A", scope="stratum")
}
#> Warning: Small bootstrap budget: use at least 999 replicates and check Monte Carlo stability for publication.
#> Warning: Small bootstrap budget: use at least 999 replicates and check Monte Carlo stability for publication.
#> Warning: Small bootstrap budget: use at least 999 replicates and check Monte Carlo stability for publication.
#>   target    estimate        SE         bias    lower     upper p_value
#> 1     C1 -0.01388889 0.1683104 -0.007154882 -0.33125 0.3034722    0.95
#> 2     C2 -0.01388889 0.1870143  0.044051627 -0.36875 0.3409722    0.96
#>   p_adjusted critical   estimand    ci_method ci_level adjustment_family
#> 1       0.95 1.885571 unweighted simultaneous     0.95            1.high
#> 2       0.96 1.897508 unweighted simultaneous     0.95             1.low
#>   B_requested B_valid           bootstrap_method
#> 1          99      99 stratified cases bootstrap
#> 2          99      99 stratified cases bootstrap
#>                                         bootstrap_scope
#> 1 independent complete responses within treatment cells
#> 2 independent complete responses within treatment cells
#>                   inference_status comparison_factor stratum group1 group2
#> 1 exploratory; calibration pending                 A    high      a      b
#> 2 exploratory; calibration pending                 A     low      a      b
#>     cell1   cell2 adjustment_scope
#> 1 a::high b::high          stratum
#> 2  a::low  b::low          stratum
#>                                         adjustment
#> 1 centered fixed-scale bootstrap maximum statistic
#> 2 centered fixed-scale bootstrap maximum statistic
```
