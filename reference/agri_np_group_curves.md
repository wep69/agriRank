# Conditional curves and pairwise contrasts on common support

Evaluates each group on its common observed numeric range within the
fixed qualitative stratum. Differences are group1 minus group2 on the
response scale. Other numeric covariates are fixed, not averaged; joint
support is not guaranteed. For independent plots, optional common
bootstrap draws give two separate exploratory simultaneous bands, one
for all curves and one for all contrasts. No global interaction test or
inference for blocked/spatial fits is implied.

## Usage

``` r
agri_np_group_curves(object,predictor,group,fixed=list(),n=50L,
 B=0L,level=.95,seed=1,min_valid=.8)
```

## Arguments

- object:

  Continuous agriRank regression fit.

- predictor:

  Numeric modeled predictor name.

- group:

  Modeled factor name.

- fixed:

  Named list giving every remaining predictor, block and coordinate.

- n:

  Grid size per level.

- B:

  Zero or number of independent cases bootstrap replicates.

- level:

  Band confidence level.

- seed:

  Random seed.

- min_valid:

  Minimum valid fraction.

## Value

Curves, pairwise contrasts, common range, fixed values and optional
bootstrap ledger.

## Examples

``` r
if(requireNamespace("mgcv",quietly=TRUE)) {
 d <- expand.grid(x=0:7,g=factor(c("A","B")),r=1:3)
 d$y <- 4+d$x*(1+(d$g=="B"))+sin(d$r)
 f <- agri_np_regression(y~x+g,d,method="gam",gam_structure="varying",k=4)
 agri_np_group_curves(f,"x","g",n=10)
 d$x[d$g=="B"] <- d$x[d$g=="B"]+2
 f <- agri_np_regression(y~x+g,d,method="gam",gam_structure="varying",k=4)
 agri_np_group_curves(f,"x","g",n=8)
}
#> $curves
#>           x g       fit
#> 1  2.000000 A  6.630629
#> 2  2.714286 A  7.344915
#> 3  3.428571 A  8.059201
#> 4  4.142857 A  8.773487
#> 5  4.857143 A  9.487772
#> 6  5.571429 A 10.202058
#> 7  6.285714 A 10.916344
#> 8  7.000000 A 11.630629
#> 9  2.000000 B  4.630629
#> 10 2.714286 B  6.059201
#> 11 3.428571 B  7.487772
#> 12 4.142857 B  8.916344
#> 13 4.857143 B 10.344915
#> 14 5.571429 B 11.773487
#> 15 6.285714 B 13.202058
#> 16 7.000000 B 14.630629
#> 
#> $contrasts
#>   predictor group1 group2   estimate
#> 1  2.000000      A      B  2.0000000
#> 2  2.714286      A      B  1.2857143
#> 3  3.428571      A      B  0.5714286
#> 4  4.142857      A      B -0.1428571
#> 5  4.857143      A      B -0.8571429
#> 6  5.571429      A      B -1.5714286
#> 7  6.285714      A      B -2.2857143
#> 8  7.000000      A      B -3.0000000
#> 
#> $range
#> [1] 2 7
#> 
#> $fixed
#> list()
#> 
#> $interpretation
#> [1] "Conditional response-scale differences, not a global interaction test. Common marginal support within the fixed qualitative stratum; additional numeric covariates may still extrapolate jointly."
#> 
#> $bootstrap
#> NULL
#> 
```
