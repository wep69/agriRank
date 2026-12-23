# Directional factorial pairwise comparisons

Returns comparisons of each requested categorical factor within all
combinations of the remaining factors, with explicit multiplicity
families.

## Usage

``` r
agri_factorial_pairs(x, factors = NULL, method = c("auto", "wilcoxon", "artc"),
  adjust = "holm", scope = c("global", "direction", "stratum"), level = .95)
```

## Arguments

- x:

  A full categorical factorial agri_rank_fit, independent or
  single-block-stratum.

- factors:

  Names of comparison factors; default all.

- method:

  Auto chooses ART-C for an ART fit, otherwise Wilcoxon. Explicit
  choices are wilcoxon or artc.

- adjust:

  P-value adjustment.

- scope:

  Global across all directions and strata, per direction, or per
  direction and stratum.

- level:

  Pointwise confidence level for ART-C.

## Details

No omnibus significance screening is applied; contrasts may be
prespecified. Scope is chosen by the researcher, not by observed
p-values. Undefined comparisons remain in the planned family. The
function does not generate letters. Native wild simultaneous p-values
cannot be treated as raw p-values here. Wilcoxon comparisons preserve
complete pairs when blocks are declared; ART-C uses the fitted random
effects and is on the aligned-rank scale.

## Value

Long comparison table with direction, conditioning stratum, family, raw
and adjusted p-values.

## Examples

``` r
set.seed(12)
d <- expand.grid(A=factor(c("a","b")),B=factor(c("x","y")),rep=1:8)
d$y <- rnorm(nrow(d))
if (requireNamespace("ARTool",quietly=TRUE) && requireNamespace("emmeans",quietly=TRUE)) {
  f <- np_factorial(y~A*B,d,method="ART")
  agri_factorial_pairs(f)
  agri_factorial_pairs(f,factors="A",scope="direction")
  agri_factorial_pairs(f,method="wilcoxon",scope="stratum")
}
#> Warning: For multifactor ART contrasts, ARTool's ART-C procedure is preferred. The generic comparisons below operate on observed treatment cells and preserve blocks when a complete paired block comparison is available.
#> Warning: For multifactor ART contrasts, ARTool's ART-C procedure is preferred. The generic comparisons below operate on observed treatment cells and preserve blocks when a complete paired block comparison is available.
#>   stratum group1 group2 paired_by_block        A cliff_delta hodges_lehmann
#> 1       x      a      b           FALSE 0.218750    -0.56250     -1.0786377
#> 2       y      a      b           FALSE 0.625000     0.25000      0.3819806
#> 3       a      x      y           FALSE 0.375000    -0.25000     -0.5260022
#> 4       b      x      y           FALSE 0.828125     0.65625      0.7183680
#>   median_paired_difference n_pairs
#> 1                       NA      NA
#> 2                       NA      NA
#> 3                       NA      NA
#> 4                       NA      NA
#>                               effect_definition    p_value status p_adjusted
#> 1 cross-cell superiority; Cliff delta; HL shift 0.06608192     ok 0.06608192
#> 2 cross-cell superiority; Cliff delta; HL shift 0.43089704     ok 0.43089704
#> 3 cross-cell superiority; Cliff delta; HL shift 0.43089704     ok 0.43089704
#> 4 cross-cell superiority; Cliff delta; HL shift 0.03132413     ok 0.03132413
#>   adjustment adjustment_scope comparison_factor family_id adjustment_family
#> 1       holm          stratum                 A     A | x               1.x
#> 2       holm          stratum                 A     A | y               1.y
#> 3       holm          stratum                 B     B | a               2.a
#> 4       holm          stratum                 B     B | b               2.b
#>   comparison_route
#> 1         wilcoxon
#> 2         wilcoxon
#> 3         wilcoxon
#> 4         wilcoxon
```
