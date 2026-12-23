# Exploratory directional letters at selected regression grid points

Calls the joint curve bootstrap and summarizes zero exclusion from the
simultaneous pairwise contrast bands at selected grid points. No
p-values are invented. Letters are exploratory pending calibration and
not comparable across doses. Fixed numeric covariates may extrapolate
jointly. Blocked and spatial fits are not supported.

## Usage

``` r
agri_np_curve_cld(object,predictor,group,fixed=list(),n=50L,indices=NULL,
 B=1999L,level=.95,seed=1,min_valid=.8)
```

## Arguments

- object:

  Continuous agriRank regression fit with independent observations.

- predictor:

  Numeric predictor.

- group:

  Modeled categorical factor.

- fixed:

  Explicit fixed values for other predictors.

- n:

  Common grid size.

- indices:

  Grid point indices; default first, middle, last.

- B:

  Bootstrap replicates.

- level:

  Simultaneous band confidence level.

- seed:

  Random seed.

- min_valid:

  Minimum valid proportion.

## Value

A list with selected-dose table, curves, contrasts, bootstrap
diagnostics and caption.

## Examples

``` r
if (FALSE) { # \dontrun{
 d <- expand.grid(x=0:7,g=factor(c("A","B")),r=1:5)
 d$y <- 4+d$x*(1+(d$g=="B"))+sin(d$r)
 f <- agri_np_regression(y~x+g,d,method="gam",gam_structure="varying",k=4)
 agri_np_curve_cld(f,"x","g",n=8,B=99)
} # }
```
