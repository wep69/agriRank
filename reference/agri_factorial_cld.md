# Directional compact letters for categorical factorials

Computes all conditional directional comparisons from the fit and
verifies that every rejected pair has disjoint letters and every
nonrejected pair shares a token. Factor order follows the declared
predictors. The first direction uses lowercase, the second uppercase and
the third Greek tokens. Tokens beyond the first alphabet cycle have
numeric suffixes; spaces delimit tokens and vertical bars delimit
directions. Letters are not equivalence and do not test the overall
interaction. Interpret the global interaction before requesting
directional comparisons; this function does not impose an automatic
omnibus significance gate. Descriptive medians and quartiles need not be
the inferential estimand. Global adjustment is the default. Complete
finite responses and a complete factorial grid are required.

## Usage

``` r
agri_factorial_cld(x,method=c("auto","wilcoxon","artc"),adjust="holm",
 scope=c("global","direction","stratum"),alpha=.05)
```

## Arguments

- x:

  A fitted agriRank categorical factorial.

- method:

  Comparison route. Auto selects ART-C for ART fits and Wilcoxon
  otherwise.

- adjust:

  P-value adjustment method.

- scope:

  Adjustment family scope.

- alpha:

  Strict rejection threshold.

## Value

A list of cell summaries, original comparisons, factors, alpha, caption
and observed responses.

## Examples

``` r
if(requireNamespace("multcompView",quietly=TRUE) && requireNamespace("ARTool",quietly=TRUE)) {
 d <- expand.grid(A=factor(c("a","b")),B=factor(c("x","y")),r=1:6)
 d$y <- as.numeric(d$A)*d$r+as.numeric(d$B)
 f <- np_factorial(y~A*B,d,method="ART")
 agri_factorial_cld(f,method="wilcoxon")
}
#> Warning: For multifactor ART contrasts, ARTool's ART-C procedure is preferred. The generic comparisons below operate on observed treatment cells and preserve blocks when a complete paired block comparison is available.
#> Warning: For multifactor ART contrasts, ARTool's ART-C procedure is preferred. The generic comparisons below operate on observed treatment cells and preserve blocks when a complete paired block comparison is available.
#> $table
#>   A B letter_1 letter_2 cell n median   q1    q3 letters_combined
#> 1 a x        a        A a::x 6    4.5 3.25  5.75            a | A
#> 2 a y        a        A a::y 6    5.5 4.25  6.75            a | A
#> 3 b x        a        A b::x 6    8.0 5.50 10.50            a | A
#> 4 b y        a        A b::y 6    9.0 6.50 11.50            a | A
#> 
#> $comparisons
#>   stratum group1 group2 paired_by_block         A cliff_delta hodges_lehmann
#> 1       x      a      b           FALSE 0.2083333  -0.5833333           -3.5
#> 2       y      a      b           FALSE 0.2083333  -0.5833333           -3.5
#> 3       a      x      y           FALSE 0.3472222  -0.3055556           -1.0
#> 4       b      x      y           FALSE 0.4166667  -0.1666667           -1.0
#>   median_paired_difference n_pairs
#> 1                       NA      NA
#> 2                       NA      NA
#> 3                       NA      NA
#> 4                       NA      NA
#>                               effect_definition   p_value status p_adjusted
#> 1 cross-cell superiority; Cliff delta; HL shift 0.1074532     ok  0.4298128
#> 2 cross-cell superiority; Cliff delta; HL shift 0.1074532     ok  0.4298128
#> 3 cross-cell superiority; Cliff delta; HL shift 0.4192446     ok  0.8384892
#> 4 cross-cell superiority; Cliff delta; HL shift 0.6889206     ok  0.8384892
#>   adjustment adjustment_scope comparison_factor family_id adjustment_family
#> 1       holm           global                 A     A | x               all
#> 2       holm           global                 A     A | y               all
#> 3       holm           global                 B     B | a               all
#> 4       holm           global                 B     B | b               all
#>   comparison_route
#> 1         wilcoxon
#> 2         wilcoxon
#> 3         wilcoxon
#> 4         wilcoxon
#> 
#> $factors
#> [1] "A" "B"
#> 
#> $alpha
#> [1] 0.05
#> 
#> $adjustment
#> [1] "holm"
#> 
#> $scope
#> [1] "global"
#> 
#> $caption
#> [1] "A: lowercase; B: uppercase. Compare letters only within the same direction and fixed levels of all other factors. Shared letters indicate failure to reject, not equivalence. Observed medians and quartiles are descriptive; letters use wilcoxon; adjustment: holm; scope: global; alpha: 0.05."
#> 
#> $response
#> [1] "y"
#> 
#> $observed
#>    cell value
#> 1  a::x     2
#> 2  b::x     3
#> 3  a::y     3
#> 4  b::y     4
#> 5  a::x     3
#> 6  b::x     5
#> 7  a::y     4
#> 8  b::y     6
#> 9  a::x     4
#> 10 b::x     7
#> 11 a::y     5
#> 12 b::y     8
#> 13 a::x     5
#> 14 b::x     9
#> 15 a::y     6
#> 16 b::y    10
#> 17 a::x     6
#> 18 b::x    11
#> 19 a::y     7
#> 20 b::y    12
#> 21 a::x     7
#> 22 b::x    13
#> 23 a::y     8
#> 24 b::y    14
#> 
#> attr(,"class")
#> [1] "agri_factorial_cld"
```
