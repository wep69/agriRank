# agriRank

**Design-aware rank-based, permutation and robust inference for
agricultural experiments.**

Development version **0.99.0.9007** (release candidate).

`agriRank` treats the experimental design as part of the statistical
model. The randomization structure is declared once, validated, and then
carried through rank-based tests, permutation inference, effect
estimation, multiplicity-adjusted contrasts, nonparametric regression,
prediction intervals and reporting. It covers completely randomized,
randomized complete block, factorial, split-plot, split-split,
strip-plot, multi-environment, multivariate, repeated-measures and
incomplete repeated-measures experiments.

- Documentation site: <https://wep69.github.io/agriRank/>
- Source repository: <https://github.com/wep69/agriRank>
- Bug reports: <https://github.com/wep69/agriRank/issues>

## Installation

`agriRank` requires R `>= 4.1.0`. Install one of the helper packages
used below:

``` r

install.packages(c("remotes", "pak"))
```

Two dependency levels are used throughout this section:

- **Minimal**: only hard dependencies (`Imports`), no vignettes. Enough
  for the core workflow and Example 1 and Example 5.
- **Full**: suggested packages (`Suggests`) as well, which provide the
  optional backends used in Examples 2-4 and the vignette builders.
  Required to build the vignettes from source.

### With `remotes`

``` r

# 1. Minimal install from GitHub (default branch, hard dependencies, no vignettes)
remotes::install_github("wep69/agriRank")

# 2. Full install: suggested backends and vignettes built locally
#    (needs pandoc and takes a few minutes because all vignettes are executed)
remotes::install_github("wep69/agriRank",
                        dependencies = TRUE,
                        build_vignettes = TRUE)

# 3. Pin a branch or a specific commit
remotes::install_github("wep69/agriRank", ref = "main")
remotes::install_github("wep69/agriRank", ref = "<commit-sha>")

# 4. Install from a local clone of the repository
remotes::install_local("path/to/agriRank",
                       dependencies = TRUE,
                       build_vignettes = TRUE)

# 5. Install from a source tarball (built with R CMD build)
remotes::install_local("path/to/agriRank_0.99.0.9007.tar.gz",
                       dependencies = TRUE)
```

### With `pak`

``` r

# 1. Minimal install from GitHub (default branch, hard dependencies, no vignettes)
pak::pak("wep69/agriRank")

# 2. Full install: suggested backends
pak::pak("wep69/agriRank", dependencies = TRUE)

# 3. Pin a branch or a specific commit
pak::pak("wep69/agriRank@main")
pak::pak("wep69/agriRank@<commit-sha>")

# 4. Install from a local clone (package tree)
pak::local_install("path/to/agriRank", dependencies = TRUE)

# 5. Install from a source tarball
pak::pkg_install("local::path/to/agriRank_0.99.0.9007.tar.gz",
                 dependencies = TRUE)
```

`pak` does not build vignettes by default. To build them from a package
tree, enable vignette building and make sure the vignette builder
packages are installed (`dependencies = TRUE`):

``` r

options(pkg.build_vignettes = TRUE)   # or Sys.setenv(PKG_BUILD_VIGNETTES = "true")
pak::local_install("path/to/agriRank", dependencies = TRUE)
```

A source tarball produced by `R CMD build agriRank` already contains the
built vignettes in `inst/doc`, so installing that tarball does not
rebuild them.

### Check the installation

``` r

packageVersion("agriRank")
vignette(package = "agriRank")
browseVignettes("agriRank")
```

## Five self-contained examples

Each example runs on its own and starts from a simulated data set with
fixed seeds. The outputs shown below were produced with `agriRank`
0.99.0.9007 on R 4.6.2 (Windows x64) on 2026-12-23. Examples 2-4 use the
suggested packages `rankFD`, `mgcv` and `permuco`, which are installed
by `dependencies = TRUE`.

### 1. Randomized complete block design

Friedman rank test, relative effects and Holm-adjusted within-block
pairwise comparisons.

``` r

library(agriRank)

dat <- simulate_agri("rcbd", seed = 101, n = 8)
des <- agri_design(yield ~ treatment, data = dat, design = "rcbd", block = block)
fit <- agri_rank(des)

print(fit$omnibus, digits = 4)
print(agri_effects(fit)[, c("cell", "n", "median", "relative_effect")], digits = 4)
print(agri_pairs(fit)[, c("group1", "group2", "cliff_delta", "p_value", "p_adjusted")], digits = 4)
```

``` text
     effect statistic df  p_value
1 treatment     15.15  3 0.001693
  cell n median relative_effect
1    A 8  2.747          0.2188
2    B 8  3.327          0.4297
3    C 8  4.209          0.6016
4    D 8  4.594          0.7500
  group1 group2 cliff_delta p_value p_adjusted
1      A      B       -0.75 0.05871     0.2348
2      A      C       -1.00 0.01427     0.0856
3      A      D       -1.00 0.01427     0.0856
4      B      C       -0.25 0.29362     0.4679
5      B      D       -0.75 0.10733     0.3220
6      C      D       -0.25 0.23395     0.4679
```

### 2. Factorial experiment

Rank-based factorial omnibus tests (`rankFD`), bootstrap interaction
contrasts and a factorial compact letter display.

``` r

library(agriRank)

fac <- simulate_agri("factorial", seed = 202, n = 6)
des_fac <- agri_design(yield ~ A * B, data = fac, design = "factorial")
fit_fac <- agri_rank(des_fac)

print(fit_fac$omnibus, digits = 4)
print(agri_interaction(fit_fac, seed = 1)[, c("contrast", "estimate", "p_value", "p_adjusted")], digits = 4)
cld <- agri_factorial_cld(fit_fac)
print(cld$table[, c("cell", "n", "median", "letters_combined")], digits = 4)
```

``` text
  effect statistic    df p_value   df1   df2
1      A    31.663 1.000  0.0000 1.000 19.66
2      B     4.965 1.739  0.0215 1.739 19.66
3    A:B     2.012 1.739  0.1643 1.739 19.66
                              contrast estimate p_value p_adjusted
1 I1 | all | A[A1 vs A2] x B[B1 vs B2] -0.25926 0.04730    0.09460
2 I2 | all | A[A1 vs A2] x B[B1 vs B3] -0.30093 0.01791    0.05374
3 I3 | all | A[A1 vs A2] x B[B2 vs B3] -0.04167 0.81371    0.81371
    cell n median letters_combined
1 A1::B1 6  3.608            a | A
2 A1::B2 6  4.826          a | A B
3 A1::B3 6  5.028            a | B
4 A2::B1 6  6.384            b | A
5 A2::B2 6  6.176            a | A
6 A2::B3 6  7.135            a | A
```

### 3. Nonparametric dose-response regression

A block-adjusted GAM fit of yield on dose, its optimum and diagnostics,
a split-conformal prediction interval that splits by block, and
empirical coverage of the interval.

``` r

library(agriRank)

d <- simulate_agri("dose_response", seed = 303, n = 6)
fit <- agri_np_regression(yield ~ dose, data = d, method = "gam", block = block)

print(agri_np_optimum(fit))
dg <- agri_np_diagnostics(fit)
print(dg$metrics[, c("n", "RMSE", "MAE", "Spearman")], digits = 4)
print(dg$r2[, c("pseudo_r2", "spearman_r2", "effective_df")], digits = 4)
der <- agri_np_derivative(fit)
print(der[which.min(abs(der$derivative)), c("x", "derivative")], digits = 4, row.names = FALSE)
cf <- agri_np_conformal(fit, newdata = d, level = 0.90, seed = 1)
print(head(as.data.frame(cf), 3), digits = 3)
cov <- agri_np_coverage(cf, data = d)
data.frame(target = cov$target, empirical = round(cov$empirical, 4),
           mean_width = round(cov$mean_width, 4), n = cov$n)
```

``` text
  predictor  optimum fitted_response objective at_boundary    support
1      dose 218.8377        5.236706       max       FALSE continuous
   n   RMSE    MAE Spearman
1 48 0.2208 0.1831   0.8962
  pseudo_r2 spearman_r2 effective_df
1    0.9227      0.8032        3.629
     x derivative
 218.1  5.204e-05
   block dose yield  fit lower upper
1     B1    0  2.65 3.08  2.57  3.60
7     B1   40  3.85 3.71  3.19  4.22
13    B1   80  4.07 4.28  3.77  4.80
  target empirical mean_width  n
1    0.9    0.9792      1.029 48
```

### 4. Multi-environment trial

[`agri_multienv()`](https://wep69.github.io/agriRank/reference/agri_multienv.md)
injects the environment factor and the genotype-by-environment
interaction into the model. Permutation inference (`permuco`) preserves
the within-environment block stratum, reported as `.agri_env_block`.

``` r

library(agriRank)

met <- simulate_agri("multienv", seed = 404, n = 6)
fit_met <- agri_multienv(yield ~ genotype, data = met, environment = environment, block = block,
                         method = "permuco", B = 4999, seed = 1)

fit_met$method
print(fit_met$omnibus[, c("effect", "statistic", "df", "p_value")], digits = 4)
```

``` text
[1] "permuco"
                effect statistic df p_value
1      .agri_env_block    0.6189 17  0.7732
2             genotype    3.9785  3  0.0152
3          environment    0.3192  2  0.8584
4 genotype:environment    0.6217  6  0.6971
```

### 5. Repeated measures with missing observations

A repeated-measures design with missing responses, its missingness
report, and the experimental native wild-bootstrap repeated-measures
engine.

``` r

library(agriRank)

dr <- simulate_agri("repeated_missing", seed = 606, n = 8, missing_rate = 0.15)
des_r <- agri_design(height ~ treatment * time, data = dr, design = "repeated", subject = subject, within = time)

mr <- agri_missing_report(des_r)
data.frame(rows = mr$n_rows, missing = mr$n_missing, rate = round(mr$missing_rate, 3))

fit_r <- agri_repeated(des_r, backend = "native_wild", B = 1999, missing_assumption = "MCAR", seed = 1)
fit_r$method
print(fit_r$omnibus[, c("effect", "df", "p_boot", "p_asymptotic")], digits = 4)
```

``` text
  rows missing  rate
1   64       9 0.141
[1] "incomplete_wild"
          effect    df p_boot p_asymptotic
1      treatment 1.000 0.0175    4.334e-03
2           time 2.896 0.0005    1.976e-05
3 treatment:time 2.896 0.2850    2.547e-01
```

The `native_wild` backend is experimental; see
[`?agri_repeated`](https://wep69.github.io/agriRank/reference/agri_repeated.md)
and the repeated-measures vignette for its assumptions and scope.

## Documentation

The package ships 25 vignettes covering design declaration, rank and
permutation inference, effect estimation, contrasts and compact letter
displays, nonparametric and integer-support regression, conformal
uncertainty, multi-environment trials, repeated measures with missing
data, graphics, reporting and complete agronomic case studies. Every
exported function has a reference page with executable examples.

``` r

vignette(package = "agriRank")
?agri_design
?agri_rank
```

The development version has been checked locally and on win-builder for
R-oldrelease, R-release and R-devel; see `cran-comments.md` for the
validation record of the current candidate.

## Statistical principles

1.  Analyze the design that was randomized.
2.  Define the estimand before interpreting a test.
3.  Do not choose a method solely from a normality-test p-value.
4.  Preserve blocking, whole-plot, subject and repeated-measures
    dependence.
5.  Prefer effect estimates and uncertainty over letter displays alone.
6.  Treat missingness assumptions as scientific assumptions, not as
    conclusions from a diagnostic test.
7.  Use sensitivity analysis to assess stability, never to choose the
    smallest p-value.

## Citation

``` r

citation("agriRank")
```
