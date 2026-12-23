# Format directional letter tables

Formats the original result without recomputing tests. Long tables
retain numeric estimates and separate alphabets. Wide tables put the
last factor in columns. Caption is stored as an attribute.

## Usage

``` r
agri_cld_table(x,digits=2L,layout=c("long","wide"),decimal_mark=".")
```

## Arguments

- x:

  A factorial or curve CLD result.

- digits:

  Decimal places.

- layout:

  Long or wide; wide for categorical factorials only.

- decimal_mark:

  Period or comma.

## Value

A data frame with caption attribute.

## Examples

``` r
if (FALSE) agri_cld_table(agri_factorial_cld(fit),layout="wide") # \dontrun{}
```
