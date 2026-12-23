# Effect and contrast figures

Forest display of stored intervals. Does not infer significance from
interval overlap, or mix families. Explicit interval description is
required.

## Usage

``` r
agri_effect_plot(data, label = "target", reference = NULL,
  interval_label, estimate_unit = NULL, family = NULL, letters = NULL)
```

## Arguments

- data:

  Stored data frame or editorial object with estimate, lower and upper.

- label:

  Column identifying targets.

- reference:

  Optional null reference on the estimand scale.

- interval_label:

  Required description of interval type and confidence level.

- estimate_unit:

  Optional estimand unit.

- family:

  Optional column defining separate display panels.

- letters:

  Optional column with already computed letters.

## Value

An editable ggplot object. No inference is recalculated.

## Examples

``` r
d <- data.frame(target = c("A", "B"), estimate = c(.4,.6),
  lower = c(.3,.5), upper = c(.5,.7))
agri_effect_plot(d, reference = .5, interval_label = "Illustrative intervals")
```
