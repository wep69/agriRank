# Agronomic and economic surface optimization on feasible grids

Reports all tied finite-grid optima of the fitted response or net
response in output-equivalent units. The hull is computed in the fixed
qualitative stratum; interpolation across sparse regions is not
guaranteed by hull membership. For independent plots, optional
exploratory simultaneous bands give a set of candidate optima by band
inversion. Prices are fixed. No extrapolation beyond the two-axis hull,
global continuous optimum, or inference for blocked/spatial fits is
claimed.

## Usage

``` r
agri_np_surface_candidates(object,predictors,fixed=list(),
 support=c("observed","hull"),n=40L,objective=c("max","min"),
 price_ratios=NULL,B=0L,level=.95,seed=1,min_valid=.8)
```

## Arguments

- object:

  Continuous fitted agriRank regression.

- predictors:

  Two distinct numeric modeled predictors.

- fixed:

  Named fixed values for all other predictors, block and coordinates.

- support:

  Observed combinations (default) or a grid inside their convex hull.

- n:

  Grid size per axis for hull option.

- objective:

  Maximize or minimize.

- price_ratios:

  Optional two named nonnegative input/output price ratios, for
  maximization.

- B:

  Zero or bootstrap replicate count.

- level:

  Band level.

- seed:

  Random seed.

- min_valid:

  Minimum valid bootstrap fraction.

## Value

List containing feasible grid, fit, cost, utility, optimal indicator and
optional candidate set and bootstrap diagnostics.

## Examples

``` r
if(requireNamespace("mgcv",quietly=TRUE)) {
 d <- expand.grid(x=0:5,z=0:5,r=1:3); d <- subset(d,x+z<=5)
 d$y <- 12-(d$x-2)^2-(d$z-2)^2+sin(d$r)*.1
 f <- agri_np_regression(y~x+z,d,method="gam",k=4)
 agri_np_surface_candidates(f,c("x","z"))
 agri_np_surface_candidates(f,c("x","z"),support="hull",n=12)
 agri_np_surface_candidates(f,c("x","z"),price_ratios=c(x=.2,z=.4))
}
#> $table
#>    x z        fit input_cost   utility point_optimal
#> 1  0 0  4.1513299        0.0  4.151330         FALSE
#> 2  1 0  6.9617155        0.2  6.761716         FALSE
#> 3  2 0  8.2503790        0.4  7.850379         FALSE
#> 4  3 0  7.1650281        0.6  6.565028         FALSE
#> 5  4 0  3.8674131        0.8  3.067413         FALSE
#> 6  5 0 -0.6968586        1.0 -1.696859         FALSE
#> 7  0 1  6.9617155        0.4  6.561716         FALSE
#> 8  1 1  9.7721011        0.6  9.172101         FALSE
#> 9  2 1 11.0607646        0.8 10.260765         FALSE
#> 10 3 1  9.9754138        1.0  8.975414         FALSE
#> 11 4 1  6.6777988        1.2  5.477799         FALSE
#> 12 0 2  8.2503790        0.8  7.450379         FALSE
#> 13 1 2 11.0607646        1.0 10.060765         FALSE
#> 14 2 2 12.3494280        1.2 11.149428          TRUE
#> 15 3 2 11.2640772        1.4  9.864077         FALSE
#> 16 0 3  7.1650281        1.2  5.965028         FALSE
#> 17 1 3  9.9754138        1.4  8.575414         FALSE
#> 18 2 3 11.2640772        1.6  9.664077         FALSE
#> 19 0 4  3.8674131        1.6  2.267413         FALSE
#> 20 1 4  6.6777988        1.8  4.877799         FALSE
#> 21 0 5 -0.6968586        2.0 -2.696859         FALSE
#> 
#> $objective
#> [1] "max"
#> 
#> $support
#> [1] "observed"
#> 
#> $fixed
#> list()
#> 
#> $price_ratios
#>   x   z 
#> 0.2 0.4 
#> 
#> $bootstrap
#> NULL
#> 
#> $interpretation
#> [1] "Finite-grid conditional optimum. Hull membership prevents geometric extrapolation in two axes only, not sparse interior or joint extrapolation with fixed numeric covariates. No global continuous optimum is implied."
#> 
```
