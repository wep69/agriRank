# Plot stored derivatives

Displays a single stored derivative curve and optional ordered intervals
at evaluated grid points. The zero reference does not determine
significance or critical points.

## Usage

``` r
agri_derivative_plot(x, predictor, predictor_unit = NULL,
  derivative_unit = NULL, interval_label = NULL)
```

## Arguments

- x:

  Stored derivative bootstrap object or data frame containing derivative
  and optional lower and upper.

- predictor:

  Numeric predictor column.

- predictor_unit:

  Optional predictor unit.

- derivative_unit:

  Optional derivative unit.

- interval_label:

  Explicit stored interval description; object method used if available.

## Value

An editable ggplot object; no statistical computation is repeated.

## Examples

``` r
d <- data.frame(dose=1:4, derivative=c(2,1,0,-1))
agri_derivative_plot(d,"dose")

d$lower <- d$derivative-0.5; d$upper <- d$derivative+0.5
agri_derivative_plot(d,"dose",interval_label="Illustrative limits")

agri_derivative_plot(d[4:1,],"dose",derivative_unit="kg/ha per dose",
 interval_label="Illustrative limits")
```
