# Finite-grid agronomic and economic decisions for nonlinear dose fits

For every price scenario, directly evaluates predicted response minus
cost on a finite feasible grid inside observed support. Zero price ratio
gives the agronomic decision. All ties are retained, including plateau
points. These are point decisions conditional on the fitted model and
fixed prices, not confidence intervals or global continuous optima.

## Usage

``` r
agri_dose_decision(object,doses=NULL,price_ratios=c(agronomic=0),n=201L)
```

## Arguments

- object:

  Fitted plateau or dose-growth object.

- doses:

  Optional feasible candidate dose vector.

- price_ratios:

  Nonnegative input/output price ratios, optionally named by scenario.

- n:

  Default grid size.

## Value

Full decision table, all optimum rows and support.

## Examples

``` r
d <- data.frame(x=rep(0:7,each=3)); d$y <- 2+3*pmin(d$x,4)
 f <- agri_np_plateau(y~x,d)
 agri_dose_decision(f,0:7)
#> $table
#>    scenario price_ratio dose fit utility optimal
#> 1 agronomic           0    0   2       2   FALSE
#> 2 agronomic           0    1   5       5   FALSE
#> 3 agronomic           0    2   8       8   FALSE
#> 4 agronomic           0    3  11      11   FALSE
#> 5 agronomic           0    4  14      14    TRUE
#> 6 agronomic           0    5  14      14    TRUE
#> 7 agronomic           0    6  14      14    TRUE
#> 8 agronomic           0    7  14      14    TRUE
#> 
#> $optima
#>    scenario price_ratio dose fit utility optimal
#> 5 agronomic           0    4  14      14    TRUE
#> 6 agronomic           0    5  14      14    TRUE
#> 7 agronomic           0    6  14      14    TRUE
#> 8 agronomic           0    7  14      14    TRUE
#> 
#> $support
#> [1] 0 7
#> 
#> $interpretation
#> [1] "Conditional point decisions on supplied finite grid; all ties retained. Fixed prices; no confidence set or global continuous optimum."
#> 
 agri_dose_decision(f,0:7,c(low=.5,high=4))
#> $table
#>    scenario price_ratio dose fit utility optimal
#> 1       low         0.5    0   2     2.0   FALSE
#> 2       low         0.5    1   5     4.5   FALSE
#> 3       low         0.5    2   8     7.0   FALSE
#> 4       low         0.5    3  11     9.5   FALSE
#> 5       low         0.5    4  14    12.0    TRUE
#> 6       low         0.5    5  14    11.5   FALSE
#> 7       low         0.5    6  14    11.0   FALSE
#> 8       low         0.5    7  14    10.5   FALSE
#> 9      high         4.0    0   2     2.0    TRUE
#> 10     high         4.0    1   5     1.0   FALSE
#> 11     high         4.0    2   8     0.0   FALSE
#> 12     high         4.0    3  11    -1.0   FALSE
#> 13     high         4.0    4  14    -2.0   FALSE
#> 14     high         4.0    5  14    -6.0   FALSE
#> 15     high         4.0    6  14   -10.0   FALSE
#> 16     high         4.0    7  14   -14.0   FALSE
#> 
#> $optima
#>   scenario price_ratio dose fit utility optimal
#> 5      low         0.5    4  14      12    TRUE
#> 9     high         4.0    0   2       2    TRUE
#> 
#> $support
#> [1] 0 7
#> 
#> $interpretation
#> [1] "Conditional point decisions on supplied finite grid; all ties retained. Fixed prices; no confidence set or global continuous optimum."
#> 
 agri_dose_decision(f,seq(0,7,.5),c(agronomic=0,market=1))
#> $table
#>     scenario price_ratio dose  fit utility optimal
#> 1  agronomic           0  0.0  2.0     2.0   FALSE
#> 2  agronomic           0  0.5  3.5     3.5   FALSE
#> 3  agronomic           0  1.0  5.0     5.0   FALSE
#> 4  agronomic           0  1.5  6.5     6.5   FALSE
#> 5  agronomic           0  2.0  8.0     8.0   FALSE
#> 6  agronomic           0  2.5  9.5     9.5   FALSE
#> 7  agronomic           0  3.0 11.0    11.0   FALSE
#> 8  agronomic           0  3.5 12.5    12.5   FALSE
#> 9  agronomic           0  4.0 14.0    14.0    TRUE
#> 10 agronomic           0  4.5 14.0    14.0    TRUE
#> 11 agronomic           0  5.0 14.0    14.0    TRUE
#> 12 agronomic           0  5.5 14.0    14.0    TRUE
#> 13 agronomic           0  6.0 14.0    14.0    TRUE
#> 14 agronomic           0  6.5 14.0    14.0    TRUE
#> 15 agronomic           0  7.0 14.0    14.0    TRUE
#> 16    market           1  0.0  2.0     2.0   FALSE
#> 17    market           1  0.5  3.5     3.0   FALSE
#> 18    market           1  1.0  5.0     4.0   FALSE
#> 19    market           1  1.5  6.5     5.0   FALSE
#> 20    market           1  2.0  8.0     6.0   FALSE
#> 21    market           1  2.5  9.5     7.0   FALSE
#> 22    market           1  3.0 11.0     8.0   FALSE
#> 23    market           1  3.5 12.5     9.0   FALSE
#> 24    market           1  4.0 14.0    10.0    TRUE
#> 25    market           1  4.5 14.0     9.5   FALSE
#> 26    market           1  5.0 14.0     9.0   FALSE
#> 27    market           1  5.5 14.0     8.5   FALSE
#> 28    market           1  6.0 14.0     8.0   FALSE
#> 29    market           1  6.5 14.0     7.5   FALSE
#> 30    market           1  7.0 14.0     7.0   FALSE
#> 
#> $optima
#>     scenario price_ratio dose fit utility optimal
#> 9  agronomic           0  4.0  14      14    TRUE
#> 10 agronomic           0  4.5  14      14    TRUE
#> 11 agronomic           0  5.0  14      14    TRUE
#> 12 agronomic           0  5.5  14      14    TRUE
#> 13 agronomic           0  6.0  14      14    TRUE
#> 14 agronomic           0  6.5  14      14    TRUE
#> 15 agronomic           0  7.0  14      14    TRUE
#> 24    market           1  4.0  14      10    TRUE
#> 
#> $support
#> [1] 0 7
#> 
#> $interpretation
#> [1] "Conditional point decisions on supplied finite grid; all ties retained. Fixed prices; no confidence set or global continuous optimum."
#> 
```
