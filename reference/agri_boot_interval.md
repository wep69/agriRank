# Pointwise bootstrap intervals from supplied statistics

Computes five classical pointwise intervals using supplied estimates. No
automatic fallback or clipping of limits.

## Usage

``` r
agri_boot_interval(point, draws, level = .95,
  method = c("percentile", "basic", "normal", "bca", "studentized"),
  jackknife = NULL, se = NULL, replicate_se = NULL, min_valid = .8)
```

## Arguments

- point:

  Finite vector of observed estimates. Optional names identify targets.

- draws:

  Numeric matrix with targets in rows, joint replicates in columns.

- level:

  Pointwise confidence level.

- method:

  Interval method. Normal intervals are bias corrected.

- jackknife:

  For BCa, complete matrix of delete-one independent exchangeable unit
  estimates (rows match targets, columns match deleted units).

- se:

  For studentized intervals, positive observed standard errors, one per
  target.

- replicate_se:

  Positive replicate standard errors, same dimensions and order as
  draws.

- min_valid:

  Minimum jointly valid proportion; NULL removes the proportion
  threshold but at least two complete replicates remain necessary.

## Details

The caller must establish the validity of the resampling design,
estimator regularity and the alignment of all inputs. BCa uses the
strict-less bias convention and delete-one acceleration; degenerate
jackknife values and unresolved adjusted tails are rejected. Stratified
and complex designs require an appropriate separate influence-function
adapter and are not automatically supported. Studentization uses
replicate-specific standard errors, not a single bootstrap standard
deviation. Invalid columns are discarded jointly across targets; all
jackknife estimates must be finite. Quantile interpolation uses R type
7, so results may differ slightly from boot::boot.ci. Intervals are not
simultaneous.

## Value

Data frame containing estimates, limits, bootstrap standard errors and
biases, method, level, requested and valid replicates, and BCa
diagnostics. Attributes identify valid replicate indices and quantile
convention.

## Examples

``` r
x <- c(2, 4, 5, 7, 8, 10, 13, 16)
set.seed(42)
b <- replicate(999, {z <- sample(x, replace = TRUE); c(mean(z), sd(z)/sqrt(length(z)))})
j <- matrix(vapply(seq_along(x), function(i) mean(x[-i]), numeric(1)), nrow = 1)
agri_boot_interval(mean(x), b[1, , drop = FALSE], method = "percentile")
#>   target estimate lower upper bootstrap_se bootstrap_bias     method level
#> 1      1    8.125 5.125    11     1.536499     -0.1422673 percentile  0.95
#>   B_requested B_valid acceleration bias_correction
#> 1         999     999           NA              NA
agri_boot_interval(mean(x), b[1, , drop = FALSE], method = "bca", jackknife = j)
#>   target estimate lower  upper bootstrap_se bootstrap_bias method level
#> 1      1    8.125   5.5 11.375     1.536499     -0.1422673    bca  0.95
#>   B_requested B_valid acceleration bias_correction
#> 1         999     999   0.02411765      0.09927375
agri_boot_interval(mean(x), b[1, , drop = FALSE], method = "studentized",
  se = sd(x)/sqrt(length(x)), replicate_se = b[2, , drop = FALSE])
#>   target estimate    lower    upper bootstrap_se bootstrap_bias      method
#> 1      1    8.125 4.933749 13.25936     1.536499     -0.1422673 studentized
#>   level B_requested B_valid acceleration bias_correction
#> 1  0.95         999     999           NA              NA
```
