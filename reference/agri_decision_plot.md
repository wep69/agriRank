# Plot stored finite-grid decisions

Displays evaluated combinations, stored point optima and candidate-set
membership. One-dimensional decisions use points and optional intervals;
two-dimensional decisions use a point map, not interpolated contours.
Price scenarios are faceted.

## Usage

``` r
agri_decision_plot(x, predictors, units = NULL, utility_unit = NULL,
  interval_label = NULL)
```

## Arguments

- x:

  Stored optimum-set, surface-candidate or dose-decision result, or its
  table.

- predictors:

  One or two distinct numeric predictor columns.

- units:

  Optional one unit per predictor.

- utility_unit:

  Optional utility unit.

- interval_label:

  Stored interval description, when limits are supplied.

## Value

An editable ggplot object; no statistical computation is repeated.

## Examples

``` r
d <- data.frame(dose=1:4,utility=c(1,3,3,2),optimal=c(FALSE,TRUE,TRUE,FALSE))
agri_decision_plot(d,"dose")

d2 <- rbind(transform(d,scenario="A"),transform(d,scenario="B"))
agri_decision_plot(d2,"dose")

s <- data.frame(N=c(0,1,0),P=c(0,0,1),utility=1:3,point_optimal=c(FALSE,FALSE,TRUE))
agri_decision_plot(s,c("N","P"))
```
