# Gaussian regression with temporal or spatial residual correlation

Native nlme GLS adapter. Each group has its own independent residual
correlation matrix, with common covariance parameters. It does not fit
random intercepts or slopes, non-Gaussian outcomes, rank inference, or
an explicit bootstrap. Spatial coordinates must be distinct within group
and in an appropriate projected metric. Inspect normalized residuals and
fitted correlation, and verify the assumed covariance model.

## Usage

``` r
agri_reg_correlated(formula,data,
 correlation=c("continuous_ar1","spatial_exponential"),group=NULL,
 coordinates,method=c("REML","ML"))
```

## Arguments

- formula:

  Explicit fixed-effects mean model, with named numeric response.
  Include environment effects explicitly when desired.

- data:

  Complete data frame.

- correlation:

  Continuous-time AR1 within subjects, or exponential spatial
  correlation with nugget.

- group:

  Subject or independent environment identifier, as a column name.
  Required for temporal correlation.

- coordinates:

  One numeric time column or two numeric spatial columns in comparable
  units.

- method:

  REML or ML. Compare different fixed-effects models using ML, not REML.

## Value

Native gls fit with an agri_dependence attribute.

## Examples

``` r
if(requireNamespace("nlme",quietly=TRUE)) {
 set.seed(2)
 d <- expand.grid(time=0:5,plot=factor(1:8))
 d$y <- 3+d$time+rep(rnorm(8),each=6)+rnorm(nrow(d))
 f <- agri_reg_correlated(y~time,d,group="plot",coordinates="time")
 summary(f)
 d <- expand.grid(x=1:5,z=1:5,site=factor(1:3))
 d$y <- d$x+d$z+as.numeric(d$site)+rnorm(nrow(d))
 agri_reg_correlated(y~x+z+site,d,"spatial_exponential","site",c("x","z"))
}
#> Generalized least squares fit by REML
#>   Model: formula 
#>   Data: data 
#>   Log-restricted-likelihood: -115.4793
#> 
#> Coefficients:
#> (Intercept)           x           z       site2       site3 
#>   1.0526464   0.9569035   1.0474984   0.8686378   2.0826327 
#> 
#> Correlation Structure: Exponential spatial correlation
#>  Formula: ~x + z | site 
#>  Parameter estimate(s):
#>        range       nugget 
#> 7.461585e-01 4.103935e-08 
#> Degrees of freedom: 75 total; 70 residual
#> Residual standard error: 1.194392 
```
