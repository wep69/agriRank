# Observed distributions

Shows all finite observations and medians; boxplots show empirical
distributions and violins require estimable density. No new inference.

## Usage

``` r
agri_distribution_plot(data, response, group, facet = NULL,
  style = c("box", "violin", "points"), response_unit = NULL, seed = 1L)
```

## Arguments

- data:

  Observed data frame.

- response:

  Numeric response column.

- group:

  Categorical treatment column.

- facet:

  Optional categorical panel column.

- style:

  Boxplot, violin or points.

- response_unit:

  Optional response measurement unit.

- seed:

  Seed for display jitter.

## Value

An editable ggplot object. No inference is recalculated.

## Examples

``` r
agri_distribution_plot(iris, "Sepal.Length", "Species", response_unit = "cm")
```
