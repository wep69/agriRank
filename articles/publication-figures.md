# Publication figures and export of scientific tables

The presentation layer consumes stored numerical results, never
re-running tests or interpreting overlapping confidence intervals as
comparisons.

``` r

agri_distribution_plot(iris,"Sepal.Length","Species",response_unit="cm")
```

![](publication-figures_files/figure-html/unnamed-chunk-1-1.png)

``` r

# Illustrative stored results; not experimental inference.
d <- data.frame(target=c("Treatment A","Treatment B"),estimate=c(.4,.6),lower=c(.3,.5),upper=c(.5,.7))
agri_effect_plot(d,reference=.5,interval_label="Illustrative intervals")
```

![](publication-figures_files/figure-html/unnamed-chunk-2-1.png)

``` r

d <- data.frame(dose=1:5,fit=c(2,3,4,4.5,4.6),lower=c(1,2,3,3.5,3.6),upper=c(3,4,5,5.5,5.6))
agri_regression_plot(d,"dose",interval_label="Illustrative limits")
```

![](publication-figures_files/figure-html/unnamed-chunk-3-1.png)

For a previously computed `agri_factorial_cld` object, use
`agri_factorial_plot(cld)` and `agri_comparison_table(cld)`. Lowercase,
uppercase and Greek symbols apply only within each direction and fixed
levels of the other factors. Shared letters are not evidence of
equivalence. Medians and quartiles are descriptive. For
`agri_curve_cld`, use `agri_regression_plot(cld)`; letters derive from
stored contrast bands, not curve-band overlap. No continuous-domain
inference is implied.

``` r

tab <- agri_descriptive_table(iris,"Sepal.Length","Species",response_unit="cm")
files <- agri_export_table(tab,tempfile(fileext=".html"))
stopifnot(identical(readRDS(files["object"]),tab))
```

Choose `.csv`, `.xlsx`, `.docx`, `.html` or `.tex`. Word and Excel use
optional packages. Each export writes an RDS companion to preserve exact
numerical objects and metadata. CSV text should not be evaluated as a
spreadsheet formula. LaTeX fragments with Greek letters require a
Unicode engine and suitable font. Very wide tables may require manual
page layout. Use
[`agri_save_plot()`](https://wep69.github.io/agriRank/reference/agri_save_plot.md)
for vector or high-resolution raster output; verify fonts and final
printed size. All newly introduced intervals remain subject to
statistical calibration.

## Derivatives, decisions and bootstrap diagnostics

``` r

d <- data.frame(dose=1:4,derivative=c(2,1,0,-1))
agri_derivative_plot(d,"dose")
```

![](publication-figures_files/figure-html/unnamed-chunk-5-1.png)

``` r

s <- data.frame(dose=1:4,utility=c(1,3,3,2),optimal=c(FALSE,TRUE,TRUE,FALSE))
agri_decision_plot(s,"dose")
```

![](publication-figures_files/figure-html/unnamed-chunk-5-2.png)

``` r

agri_bootstrap_plot(c(1,2,3,NA),"distribution",target="Illustrative response")
```

![](publication-figures_files/figure-html/unnamed-chunk-5-3.png)

Use `agri_save_plot(p, "figure.png", width=180, height=120, dpi=600)`
for a previously stored plot `p`; PDF and SVG require Cairo. An RDS and
CSV metadata accompany the figure by default. Check Greek glyphs, fonts,
dimensions and clipping in the final device. These examples are
illustrative, not inferential evidence.
