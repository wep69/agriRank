# Exploratory superiority-margin tests

Reference comparisons for equivalence, noninferiority or nonsuperiority
on the centered probability-of-superiority scale.

## Usage

``` r
agri_equivalence(x, reference, lower = NULL, upper = NULL, factor = NULL,
  by = NULL, type = c("equivalence", "noninferiority", "nonsuperiority"),
  alpha = .05, adjust = "holm")
```

## Arguments

- x:

  A fitted agri_rank_fit with independent observations or complete
  unreplicated blocks.

- reference:

  Explicit reference treatment level.

- lower, upper:

  Prespecified substantive margins strictly inside (-0.5, 0.5); supply
  both for equivalence, lower only for noninferiority and upper only for
  nonsuperiority.

- factor:

  One comparison factor; remaining factors condition the comparison.

- by:

  Conditioning factors.

- type:

  Hypothesis type.

- alpha:

  One-sided significance level, below 0.5.

- adjust:

  A stats::p.adjust method, across all reference comparisons and strata.

## Details

The effect is superiority probability minus 0.5, with half credit for
ties. For independent observations, variance is estimated from two
samples of rank placements using a Welch-type t approximation; for
blocks, from the within-block superiority scores using a t
approximation. These estimands differ. No raw-unit margin or ratio is
implied. Equivalence uses the larger of the two one-sided p-values;
multiplicity adjustment then operates on the composite p-values.
Pointwise unadjusted intervals are reported at 1-2 alpha; they do not
encode the multiplicity-adjusted decision. Fewer than five observations
per group or block pairs and zero variance yield no inference. Small
samples are flagged. Failure to reject nonequivalence is inconclusive,
not proof of difference. The method is exploratory pending calibration;
the design and scientific margin must be justified before analysis. No
bootstrap or missing-block extrapolation is implied.

## Value

Data frame of estimands, margins, sample sizes, uncertainty, raw and
adjusted p-values, status and exploratory decision.

## References

Lakens D (2017). Equivalence tests. doi:10.1177/1948550617697177.

## Examples

``` r
set.seed(42)
d <- data.frame(g=factor(rep(c("control","new"),each=30)),y=rnorm(60))
f <- np_crd(y~g,d)
agri_equivalence(f, "control", -.15, .15)
#> Warning: Superiority-margin inference is exploratory until calibrated; margins are on the probability scale, not yield or other raw units.
#>   stratum comparison_factor treatment reference    estimate         SE       df
#> 1     all                 g       new   control -0.03444444 0.07692969 56.35383
#>   n_treatment n_reference margin_lower margin_upper      lower     upper
#> 1          30          30        -0.15         0.15 -0.1630975 0.0942086
#>   ci_level                            ci_method    p_lower     p_upper
#> 1      0.9 pointwise unadjusted t approximation 0.06932812 0.009921003
#>      p_value        type                                     estimand
#> 1 0.06932812 equivalence independent stochastic superiority minus 0.5
#>                             status p_adjusted adjustment
#> 1 exploratory; calibration pending 0.06932812       holm
#>                          adjustment_scope     decision
#> 1 all reference comparisons across strata inconclusive
agri_equivalence(f, "control", lower=-.10,type="noninferiority")
#> Warning: Superiority-margin inference is exploratory until calibrated; margins are on the probability scale, not yield or other raw units.
#>   stratum comparison_factor treatment reference    estimate         SE       df
#> 1     all                 g       new   control -0.03444444 0.07692969 56.35383
#>   n_treatment n_reference margin_lower margin_upper      lower     upper
#> 1          30          30         -0.1           NA -0.1630975 0.0942086
#>   ci_level                            ci_method   p_lower p_upper   p_value
#> 1      0.9 pointwise unadjusted t approximation 0.1988692      NA 0.1988692
#>             type                                     estimand
#> 1 noninferiority independent stochastic superiority minus 0.5
#>                             status p_adjusted adjustment
#> 1 exploratory; calibration pending  0.1988692       holm
#>                          adjustment_scope     decision
#> 1 all reference comparisons across strata inconclusive
agri_equivalence(f, "control", upper=.10,type="nonsuperiority")
#> Warning: Superiority-margin inference is exploratory until calibrated; margins are on the probability scale, not yield or other raw units.
#>   stratum comparison_factor treatment reference    estimate         SE       df
#> 1     all                 g       new   control -0.03444444 0.07692969 56.35383
#>   n_treatment n_reference margin_lower margin_upper      lower     upper
#> 1          30          30           NA          0.1 -0.1630975 0.0942086
#>   ci_level                            ci_method p_lower    p_upper    p_value
#> 1      0.9 pointwise unadjusted t approximation      NA 0.04298781 0.04298781
#>             type                                     estimand
#> 1 nonsuperiority independent stochastic superiority minus 0.5
#>                             status p_adjusted adjustment
#> 1 exploratory; calibration pending 0.04298781       holm
#>                          adjustment_scope
#> 1 all reference comparisons across strata
#>                                 decision
#> 1 exploratory evidence of nonsuperiority
```
