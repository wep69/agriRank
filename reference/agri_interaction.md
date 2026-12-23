# Factorial differences of differences

Tests interaction contrasts rather than testing whether separate
simple-effect p-values disagree.

## Usage

``` r
agri_interaction(x, factors = NULL, B = NULL, seed = NULL,
  adjust = "holm", level = .95)
```

## Arguments

- x:

  A full categorical factorial agri_rank_fit, independent or
  single-block-stratum.

- factors:

  At least two factors. Default all. ART currently supports only the
  full factorial interaction.

- B:

  Bootstrap budget for generic relative-effect contrasts.

- seed:

  Bootstrap seed.

- adjust:

  P-value adjustment across all requested interaction contrasts.

- level:

  Pointwise confidence level.

## Details

For ART, the function delegates differences of differences to ARTool
with interaction=TRUE, using the ordinary ART alignment for the
interaction term. This differs from ART-C simple pairwise contrasts. For
other supported fits, the function constructs tensor products of
differences on the full cell grid, conditioned on the remaining factors,
and delegates to the exploratory weighted relative-effect bootstrap Wald
contrast. These two routes do not test the same estimand. Generic
inference remains exploratory until calibrated; intervals are pointwise,
not simultaneous. No omnibus significance screen is applied.

## Value

Data frame of interaction contrasts, p-values, adjustment and estimand
metadata.

## References

Elkin et al. (2021), doi:10.1145/3472749.3474784.

## Examples

``` r
set.seed(13)
d <- expand.grid(A=factor(c("a","b")),B=factor(c("x","y")),rep=1:8)
d$y <- rnorm(nrow(d))
if (requireNamespace("ARTool",quietly=TRUE) && requireNamespace("emmeans",quietly=TRUE)) {
  f <- np_factorial(y~A*B,d,method="ART")
  agri_interaction(f)
  agri_interaction(f,adjust="bonferroni")
  agri_interaction(f,level=.9)
}
#>  A_pairwise B_pairwise estimate       SE df lower.CL upper.CL t.ratio p.value
#>  a - b      x - y          1.25 6.974123 28 -10.6139  13.1139   0.179  0.8590
#>    p_value p_adjusted estimand                                       
#>  0.8590447  0.8590447 interaction of ART aligned ranks, not raw units
#>  ci_method             ci_level adjustment adjustment_scope                   
#>  pointwise, unadjusted      0.9 holm       all requested interaction contrasts
#>  interaction_term status
#>  A:B              ok    
#> 
#> Confidence level used: 0.9 
```
