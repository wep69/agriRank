# Publication tables: numeric results and editorial presentation

Keep the numerical results separate from their presentation. Use `raw`
for further calculations, `display` for editorial use and `metadata` for
units and interpretation. These functions do not rerun inference.

``` r

library(agriRank)
d <- data.frame(cultivar=rep(c("A","B"),each=4),
                yield=c(4,5,6,5,7,8,9,8), plot=1:8)
t <- agri_descriptive_table(d,"yield","cultivar","plot","t/ha",decimal_mark=",")
t$display
```

    ##   cultivar n_rows n_observed n_nonfinite n_units_observed mean   sd median   q1
    ## 1        A      4          4           0                4 5,00 0,82   5,00 4,75
    ## 2        B      4          4           0                4 8,00 0,82   8,00 7,75
    ##     q3  min  max
    ## 1 5,25 4,00 6,00
    ## 2 8,25 7,00 9,00

``` r

t$metadata$notes
```

    ## [1] "Counts refer to rows; distinct observed units are counted only when identifiers are supplied."                                                                            
    ## [2] "Only observed groups are summarized. Non-finite responses are counted and excluded from summaries. SD is undefined for fewer than two observations; quartiles use type 7."

``` r

f <- np_crd(yield ~ cultivar,d)
agri_omnibus_table(f)$display
```

    ##     effect statistic    df p_value
    ## 1 cultivar     5.463 1.000   0.019

``` r

agri_comparison_table(agri_pairs(f))$display
```

    ##   stratum group1 group2 paired_by_block    A cliff_delta hodges_lehmann
    ## 1     all      A      B           FALSE 0.00       -1.00          -3.00
    ##   median_paired_difference n_pairs
    ## 1                       NA      NA
    ##                               effect_definition p_value status p_adjusted
    ## 1 cross-cell superiority; Cliff delta; HL shift   0.028     ok      0.028
    ##   adjustment     adjustment_scope
    ## 1       holm all requested strata

For categorical factorial results, pass a verified
[`agri_factorial_cld()`](https://wep69.github.io/agriRank/reference/agri_factorial_cld.md)
object to
[`agri_comparison_table()`](https://wep69.github.io/agriRank/reference/agri_comparison_table.md).
The raw table stays long even when the display is wide. Lowercase,
uppercase and Greek alphabets identify distinct comparison directions.
Shared letters do not establish equivalence.

``` r

dose <- data.frame(dose=rep(1:6,each=2),yield=rep(c(2,4,6,8,8,8),each=2))
f <- agri_np_plateau(yield ~ dose,dose)
agri_regression_table(f,"coefficients",response_unit="t/ha",predictor_unit="kg/ha")$display
```

    ##          term estimate
    ## 1  breakpoint    4.000
    ## 2     plateau    8.000
    ## 3 coefficient    2.000

``` r

# Illustrative stored interval, not an analysis of the above data.
b <- data.frame(estimate=2,lower=1,upper=3,B_requested=999,B_valid=990)
agri_bootstrap_table(b,"summary")$display
```

    ##   B_requested B_valid B_failed valid_fraction
    ## 1         999     990        9          0.991

The summary of successful replicates describes computational success,
not coverage. Do not interpret unadjusted intervals as simultaneous or
bootstrap frequencies as p-values. Export and publication templates are
a separate development stage.
