# Plot directional letter results

Uses the exact cell letters from the result. Factorial plots show
observations, medians and interquartile ranges with third-factor facets.
Curve plots show fitted curves and simultaneous curve bands with
selected-dose letters based on separate contrast bands. Captions explain
the families and limitations. A Unicode-capable graphics device is
recommended for Greek.

## Usage

``` r
agri_cld_plot(x,ylab=NULL)
```

## Arguments

- x:

  A factorial or curve CLD result.

- ylab:

  Optional response label with units.

## Value

A ggplot object.

## Examples

``` r
if (FALSE) agri_cld_plot(agri_factorial_cld(fit),ylab="Biomass (g)") # \dontrun{}
```
