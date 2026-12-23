# Joint bootstrap for empirical relative effects and contrasts

Resamples treatment cells or complete blocks jointly and evaluates the
same empirical mixture in every replicate.

## Usage

``` r
agri_effect_bootstrap(x, C = NULL, estimand = c("weighted", "unweighted"),
  B = 1999L, level = .95, seed = 1,
  method = c("percentile", "basic", "normal", "simultaneous"),
  parallel = FALSE, min_valid = .8, keep_replicates = FALSE)
```

## Arguments

- x:

  A relative-effect fit with independent treatment cells or independent
  complete unreplicated blocks.

- C:

  Optional zero-sum contrast matrix, with columns in treatment-cell
  order or exact cell names.

- estimand:

  Observation-weighted pooled or equal-cell-weighted empirical relative
  effects.

- B:

  Number of bootstrap replicates.

- level:

  Confidence level.

- seed:

  Integer seed; NULL only in serial mode.

- method:

  Pointwise percentile, basic, normal, or simultaneous maximum
  standardized deviation.

- parallel:

  Use the configured future plan if available.

- min_valid:

  Minimum fraction of jointly valid replicates.

- keep_replicates:

  Retain the target-by-replicate matrix, including invalid columns.

## Details

Exploratory inference, not the omnibus estimand automatically. Only
simultaneous contrasts with positive bootstrap SE produce centered
fixed-scale maximum-statistic p-values. This is not a constrained-null
or replicate-studentized test. BCa and studentization are not automated
for these rank estimands. Calibration and a valid population of sampling
units are required. Complex dependence and engine-specific effects are
rejected. Pointwise intervals are not multiplicity adjusted.

## Value

Data frame of estimates, uncertainty, methods, multiplicity families and
replicate counts, with diagnostics attributes.

## Examples

``` r
d <- data.frame(treatment = rep(c("A", "B"), each = 6),
  y = c(1,2,3,4,5,6,2,4,5,6,8,9))
f <- agri_rank(agri_design(y ~ treatment, d, "crd"))
agri_effect_bootstrap(f, B = 99)
#> Warning: Small bootstrap budget: use at least 999 replicates and check Monte Carlo stability for publication.
#>   target estimate         SE         bias     lower     upper p_value
#> 1      A    0.375 0.06960238  0.004489338 0.2638889 0.5222222      NA
#> 2      B    0.625 0.06960238 -0.004489338 0.4777778 0.7361111      NA
#>   p_adjusted critical estimand  ci_method ci_level adjustment_family
#> 1         NA       NA weighted percentile     0.95               all
#> 2         NA       NA weighted percentile     0.95               all
#>   B_requested B_valid           bootstrap_method
#> 1          99      99 stratified cases bootstrap
#> 2          99      99 stratified cases bootstrap
#>                                         bootstrap_scope
#> 1 independent complete responses within treatment cells
#> 2 independent complete responses within treatment cells
#>                   inference_status
#> 1 exploratory; calibration pending
#> 2 exploratory; calibration pending
agri_effect_bootstrap(f, estimand = "unweighted", B = 99, method = "basic")
#> Warning: Small bootstrap budget: use at least 999 replicates and check Monte Carlo stability for publication.
#>   target estimate         SE         bias     lower     upper p_value
#> 1      A    0.375 0.06960238  0.004489338 0.2277778 0.4861111      NA
#> 2      B    0.625 0.06960238 -0.004489338 0.5138889 0.7722222      NA
#>   p_adjusted critical   estimand ci_method ci_level adjustment_family
#> 1         NA       NA unweighted     basic     0.95               all
#> 2         NA       NA unweighted     basic     0.95               all
#>   B_requested B_valid           bootstrap_method
#> 1          99      99 stratified cases bootstrap
#> 2          99      99 stratified cases bootstrap
#>                                         bootstrap_scope
#> 1 independent complete responses within treatment cells
#> 2 independent complete responses within treatment cells
#>                   inference_status
#> 1 exploratory; calibration pending
#> 2 exploratory; calibration pending
agri_effect_bootstrap(f, C = matrix(c(1,-1),1), B = 99, method = "simultaneous")
#> Warning: Small bootstrap budget: use at least 999 replicates and check Monte Carlo stability for publication.
#>   target estimate        SE        bias      lower       upper p_value
#> 1     C1    -0.25 0.1392048 0.008978676 -0.5013889 0.001388889    0.12
#>   p_adjusted critical estimand    ci_method ci_level adjustment_family
#> 1       0.12 1.805893 weighted simultaneous     0.95               all
#>   B_requested B_valid           bootstrap_method
#> 1          99      99 stratified cases bootstrap
#>                                         bootstrap_scope
#> 1 independent complete responses within treatment cells
#>                   inference_status
#> 1 exploratory; calibration pending
```
