# Factorial interaction figures

Shows observations and median/interquartile summaries, with conditional
lowercase, uppercase and Greek letters from the same stored result as
the table. Third factor uses fixed-scale panels; no new comparisons.

## Usage

``` r
agri_factorial_plot(x, response_unit = NULL,
  letters = c("all", "first", "second", "third", "none"), connect = FALSE)
```

## Arguments

- x:

  A previously computed agri_factorial_cld.

- response_unit:

  Optional response unit.

- letters:

  Which directional alphabet to display, or none.

- connect:

  Connect descriptive medians within the second factor.

## Value

An editable ggplot object. No inference is recalculated.

## Examples

``` r
if (FALSE) { # \dontrun{
# cld is a previously computed agri_factorial_cld
agri_factorial_plot(cld, letters = "all")
} # }
```
