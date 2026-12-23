# Stored regression curves

Plots stored estimates and intervals on the evaluated grid, with
optional observed points. Curve letters are accepted only from a stored
curve CLD and must align with predictions. No refitting, extrapolation
or new statistical decision.

## Usage

``` r
agri_regression_plot(x, predictor = NULL, group = NULL,
  observed = NULL, response = NULL, predictor_unit = NULL,
  response_unit = NULL, interval_label = NULL, facet = FALSE)
```

## Arguments

- x:

  Stored prediction data frame, dose-growth, plateau or curve CLD
  result.

- predictor:

  Numeric predictor column for a data frame.

- group:

  Optional curve group column.

- observed:

  Optional observed data with compatible columns.

- response:

  Observed response column, also used as axis label.

- predictor_unit:

  Optional predictor unit.

- response_unit:

  Optional response unit.

- interval_label:

  Description of stored intervals when not present in metadata.

- facet:

  Use fixed-scale panels. Curve letters with multiple groups always use
  panels.

## Value

An editable ggplot object. No inference is recalculated.

## Examples

``` r
d <- data.frame(dose = 1:4, fit = c(2,4,5,5),
  lower = c(1,3,4,4), upper = c(3,5,6,6))
agri_regression_plot(d, "dose", interval_label = "Illustrative limits")
```
