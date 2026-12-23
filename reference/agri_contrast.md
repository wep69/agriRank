# Test user-defined contrasts

Tests contrasts of relative effects. Native repeated wild-rank uses
simultaneous maxT; independent cells and complete unreplicated blocks
support exploratory weighted pooled relative-effect contrasts with
bootstrap standard errors.

## Usage

``` r
agri_contrast(x, C, labels = NULL, B = NULL, seed = NULL, adjust = "holm", level = 0.95)
```

## Arguments

- x:

  An agriRank design or fitted object as documented for the function.

- C:

  Finite numeric contrast matrix with nonzero, zero-sum rows. Columns
  follow the native repeated cell grid (named columns use interaction
  labels), or levels of observed treatment-cell labels in the generic
  route. Named columns must match exactly.

- labels:

  Optional labels for rows of the contrast matrix.

- B:

  Number of bootstrap or resampling replicates. Small values are for
  examples only.

- seed:

  Random seed used for reproducible resampling.

- adjust:

  Multiplicity adjustment for generic Wald p-values. The native repeated
  route always uses maxT.

- level:

  Confidence level.

## Details

The generic route estimates contrasts of the historical
observation-weighted pooled effect, not necessarily the omnibus
estimand. It uses a stratified cases or complete-block bootstrap,
approximate Wald p-values and pointwise percentile intervals; these are
exploratory until calibration. Zero bootstrap SE yields undefined
p-values. Block resampling requires independent blocks sampled from a
relevant population. Complex dependence structures are rejected. The
vignette suite documents the experimental-design logic, estimand,
hypothesis, resampling structure, missing/unbalanced-data behavior, and
backend-specific limitations in greater depth.

## Value

A data frame of contrast estimates and uncertainty.

## References

Pauly M, Brunner E, Konietschke F (2015), DOI: 10.1111/rssb.12073.
Brunner E, Konietschke F, Pauly M, Puri ML (2017), DOI:
10.1111/rssb.12222. Konietschke F, Brunner E (2023), DOI:
10.32614/RJ-2023-029. See the package vignettes and
\`inst/references/agriRank-methods-verified.ris\` for engine-specific
verified references.

## See also

`agri_design`, `agri_rank`, `agri_effects`, `agri_report`

## Examples

``` r
# Example 1
x<-simulate_agri("repeated_missing");
d<-agri_design(height~treatment*time,x,"repeated",subject=subject,within=time);
f<-agri_rank(d,"incomplete_wild",B=299,missing_assumption="MCAR");
#> Warning: `B` = 299 is too small for confirmatory resampling inference: the smallest attainable p-value is 1/(B + 1) = 0.00333, so no result below that can be reported and the Monte Carlo error of any p-value near it is large. Use B >= 1999, or state the p floor explicitly when computing time limits the budget.
k<-nrow(f$engine$prep$cell_grid);
C<-matrix(c(1,-1,rep(0,k-2)),1);
agri_contrast(f,C,B=299)
#> Warning: Small bootstrap budget: use at least 999 replicates and check Monte Carlo stability for publication.
#>    contrast   estimate        SE  statistic p_adjusted_maxT      lower
#> C1       C1 -0.0530303 0.1244363 -0.4261643       0.7466667 -0.3086234
#>        upper B_requested B_valid ci_level adjustment
#> C1 0.2025628         299     299     0.95       maxT
#>               adjustment_scope              ci_method
#> C1 all requested contrast rows simultaneous wild maxT

# Example 2
x<-simulate_agri("repeated_missing");
d<-agri_design(height~treatment*time,x,"repeated",subject=subject,within=time);
f<-agri_rank(d,"incomplete_wild",B=299,missing_assumption="MCAR");
#> Warning: `B` = 299 is too small for confirmatory resampling inference: the smallest attainable p-value is 1/(B + 1) = 0.00333, so no result below that can be reported and the Monte Carlo error of any p-value near it is large. Use B >= 1999, or state the p floor explicitly when computing time limits the budget.
k<-nrow(f$engine$prep$cell_grid);
C<-rbind(c(1,-1,rep(0,k-2)),c(rep(0,2),1,-1,rep(0,k-4)));
agri_contrast(f,C,B=299)
#> Warning: Small bootstrap budget: use at least 999 replicates and check Monte Carlo stability for publication.
#>    contrast    estimate        SE  statistic p_adjusted_maxT      lower
#> C1       C1 -0.05303030 0.1244363 -0.4261643       0.8333333 -0.4420795
#> C2       C2 -0.06363636 0.1405887 -0.4526421       0.7600000 -0.5031860
#>        upper B_requested B_valid ci_level adjustment
#> C1 0.3360189         299     299     0.95       maxT
#> C2 0.3759133         299     299     0.95       maxT
#>               adjustment_scope              ci_method
#> C1 all requested contrast rows simultaneous wild maxT
#> C2 all requested contrast rows simultaneous wild maxT

# Example 3
x<-simulate_agri("repeated_missing");
d<-agri_design(height~treatment*time,x,"repeated",subject=subject,within=time);
f<-agri_rank(d,"incomplete_wild",B=299,missing_assumption="MCAR");
#> Warning: `B` = 299 is too small for confirmatory resampling inference: the smallest attainable p-value is 1/(B + 1) = 0.00333, so no result below that can be reported and the Monte Carlo error of any p-value near it is large. Use B >= 1999, or state the p floor explicitly when computing time limits the budget.
k<-nrow(f$engine$prep$cell_grid);
C<-diag(k)[1,,drop=FALSE]-diag(k)[k,,drop=FALSE];
agri_contrast(f,C,labels="first-last",B=299)
#> Warning: Small bootstrap budget: use at least 999 replicates and check Monte Carlo stability for publication.
#>              contrast   estimate        SE statistic p_adjusted_maxT    lower
#> first-last first-last -0.5656566 0.1357825 -4.165901      0.06666667 -1.28047
#>                upper B_requested B_valid ci_level adjustment
#> first-last 0.1491569         299     299     0.95       maxT
#>                       adjustment_scope              ci_method
#> first-last all requested contrast rows simultaneous wild maxT
```
