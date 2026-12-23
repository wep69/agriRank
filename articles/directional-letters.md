# Directional letters for agricultural factorials

Lowercase letters compare the first factor within every combination of
the other factors. Uppercase letters compare the second factor; Greek
letters compare the third. Shared tokens indicate non-rejection, not
equivalence. Specify the interaction and comparison family before
analysis; global adjustment is the default. Descriptive medians and
quartiles are not aligned-rank estimates.

``` r

d <- expand.grid(cultivar=factor(c("C1","C2")), irrigation=factor(c("I1","I2")), nitrogen=factor(c("N1","N2")), rep=1:8)
set.seed(17)
d$yield <- 25 + as.numeric(d$cultivar)*as.numeric(d$irrigation)*as.numeric(d$nitrogen) + rnorm(nrow(d))
f <- np_factorial(yield~cultivar*irrigation*nitrogen,d,method="ART")
z <- agri_factorial_cld(f,method="artc",scope="global")
agri_cld_table(z,layout="wide",decimal_mark=",")
agri_cld_plot(z,ylab="Yield (t/ha)")
```

For quantitative factors, fit a scientifically justified regression.
[`agri_np_curve_cld()`](https://wep69.github.io/agriRank/reference/agri_np_curve_cld.md)
summarizes simultaneous contrast bands at selected evaluated doses, not
differences between raw dose means. These bands are exploratory pending
calibration. Do not compare letters across doses. Use a Unicode-capable
graphics device for Greek tokens.
