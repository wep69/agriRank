# Rank-based linear regression

Validated adapter to Rfit. Fixed block terms may enter the formula, but
dependent errors and observation weights are not implemented.

## Usage

``` r
agri_rank_linear(formula, data)
```

## Arguments

- formula:

  Linear-model formula with intercept.

- data:

  Independent observations.

## Value

Native Rfit object; not yet integrated with agri_np_bootstrap.

## Examples

``` r
if(requireNamespace("Rfit",quietly=TRUE)) {
 d <- data.frame(x=1:12,y=c(2,4,5,8,9,12,14,17,18,22,24,26))
 agri_rank_linear(y~x,d)
}
#> Call:
#> rfit.default(formula = formula, data = data)
#> 
#> Coefficients:
#> (Intercept)           x 
#>  -0.9055944   2.2342657 
```
