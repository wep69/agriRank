# Plot stored bootstrap diagnostics

Displays recorded computational outcomes, warnings and descriptive
distributions without inferring convergence, coverage or significance.
Nonfinite draws are counted and omitted only from display.

## Usage

``` r
agri_bootstrap_plot(x, what = c("status", "sequence", "distribution"),
  estimate = NULL, target = NULL, bins = 30L)
```

## Arguments

- x:

  Stored result with replication ledger, ledger data frame, or a numeric
  vector of draws for distribution.

- what:

  Status counts, sequence of recorded statuses, or distribution of a
  single target.

- estimate:

  Optional stored estimate for the distribution reference.

- target:

  Required target label for distribution.

- bins:

  Positive integer histogram bin count.

## Value

An editable ggplot object; no statistical computation is repeated.

## Examples

``` r
d <- data.frame(replicate = 1:5,
                status = c("valid", "valid", "fit", "valid", "target"),
                warnings = c("", "warning", "", "", ""))
agri_bootstrap_plot(d)

agri_bootstrap_plot(d,"sequence")

agri_bootstrap_plot(c(1,2,3,NA),"distribution",estimate=2,target="Illustrative response")
```
