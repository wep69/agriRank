# Characterize missing response observations

Summarizes missingness overall and, for repeated data, by subject,
occasion, pattern, and monotone-dropout structure.

## Usage

``` r
agri_missing_report(x, response = NULL, subject = NULL, within = NULL)
```

## Arguments

- x:

  An agriRank design or fitted object as documented for the function.

- response:

  Optional response column name when a design contains more than one
  response.

- subject:

  Experimental-unit identifier for repeated or multivariate
  observations.

- within:

  Within-subject factor(s), usually time or measurement occasion.

## Details

For repeated data, the expected grid is the set of observed subjects by
observed occasion combinations. Absent rows and explicit missing
responses are counted separately; the total missing count includes both.
Duplicate subject-by-occasion rows are rejected. An occasion missing
from the entire dataset cannot be inferred. The missingness mechanism
cannot be established from observed data alone. The vignette suite
documents the experimental-design logic, estimand, hypothesis,
resampling structure, missing/unbalanced-data behavior, and
backend-specific limitations in greater depth.

## Value

An `agri_missing_report` list. Existing `n_missing` and `missing_rate`
refer to recorded rows. Additional fields `n_expected`, `n_absent_rows`,
`n_missing_total`, and `missing_rate_total` describe the inferred
repeated grid; for independent data they refer to recorded rows only.
For declared designs, `by_cell` describes missingness among recorded
rows and `cell_layout` records layout counts, not imputed values.

## References

Pauly M, Brunner E, Konietschke F (2015), DOI: 10.1111/rssb.12073.
Brunner E, Konietschke F, Pauly M, Puri ML (2017), DOI:
10.1111/rssb.12222. Konietschke F, Brunner E (2023), DOI:
10.32614/RJ-2023-029. See the package vignettes and
\`inst/references/agriRank-methods-verified.ris\` for engine-specific
verified references.

## See also

`agri_design`, `agri_rank`, `agri_effects`, `agri_report`

## Examples

``` r
# Example 1
x<-simulate_agri("repeated_missing");
d<-agri_design(height~treatment*time,x,"repeated",subject=subject,within=time);
agri_missing_report(d)
#> $response
#> [1] "height"
#> 
#> $n_rows
#> [1] 48
#> 
#> $n_missing
#> [1] 15
#> 
#> $missing_rate
#> [1] 0.3125
#> 
#> $missing_rows
#>  [1] 10 13 14 15 20 23 26 28 30 33 34 39 40 43 48
#> 
#> $n_expected
#> [1] 48
#> 
#> $n_absent_rows
#> [1] 0
#> 
#> $n_missing_total
#> [1] 15
#> 
#> $missing_rate_total
#> [1] 0.3125
#> 
#> $assumption_note
#> [1] "The missingness mechanism cannot be established from observed data alone. MCAR/MAR/MNAR assumptions require scientific justification and sensitivity analysis."
#> 
#> $repeated
#> $repeated$n_subjects
#> [1] 12
#> 
#> $repeated$n_expected
#> [1] 48
#> 
#> $repeated$n_absent_rows
#> [1] 0
#> 
#> $repeated$n_missing_total
#> [1] 15
#> 
#> $repeated$missing_rate_total
#> [1] 0.3125
#> 
#> $repeated$absent_matrix
#>                 1     2     3     4
#> control@@1  FALSE FALSE FALSE FALSE
#> control@@2  FALSE FALSE FALSE FALSE
#> control@@3  FALSE FALSE FALSE FALSE
#> control@@4  FALSE FALSE FALSE FALSE
#> control@@5  FALSE FALSE FALSE FALSE
#> control@@6  FALSE FALSE FALSE FALSE
#> treated@@7  FALSE FALSE FALSE FALSE
#> treated@@8  FALSE FALSE FALSE FALSE
#> treated@@9  FALSE FALSE FALSE FALSE
#> treated@@10 FALSE FALSE FALSE FALSE
#> treated@@11 FALSE FALSE FALSE FALSE
#> treated@@12 FALSE FALSE FALSE FALSE
#> 
#> $repeated$n_occasions
#> [1] 4
#> 
#> $repeated$complete_subjects
#> [1] 2
#> 
#> $repeated$incomplete_subjects
#> [1] 10
#> 
#> $repeated$subjects_with_no_observed_response
#> [1] 0
#> 
#> $repeated$observed_by_occasion
#>  1  2  3  4 
#> 10  7  8  8 
#> 
#> $repeated$missing_rate_by_occasion
#>         1         2         3         4 
#> 0.1666667 0.4166667 0.3333333 0.3333333 
#> 
#> $repeated$pattern_counts
#> patterns
#> 1011 1101 1110 1111 0001 0011 1010 1100 
#>    2    2    2    2    1    1    1    1 
#> 
#> $repeated$monotone_subjects
#> [1] 5
#> 
#> $repeated$nonmonotone_subjects
#> [1] 7
#> 
#> $repeated$observation_matrix
#>                 1     2     3     4
#> control@@1   TRUE  TRUE  TRUE  TRUE
#> control@@2   TRUE  TRUE  TRUE  TRUE
#> control@@3   TRUE FALSE  TRUE  TRUE
#> control@@4  FALSE FALSE FALSE  TRUE
#> control@@5   TRUE  TRUE  TRUE FALSE
#> control@@6   TRUE  TRUE FALSE  TRUE
#> treated@@7   TRUE FALSE  TRUE FALSE
#> treated@@8   TRUE FALSE  TRUE  TRUE
#> treated@@9  FALSE FALSE  TRUE  TRUE
#> treated@@10  TRUE  TRUE FALSE FALSE
#> treated@@11  TRUE  TRUE FALSE  TRUE
#> treated@@12  TRUE  TRUE  TRUE FALSE
#> 
#> 
#> $by_cell
#>   treatment time n_rows n_observed n_missing missing_rate
#> 1   control    1      6          5         1    0.1666667
#> 2   control    2      6          4         2    0.3333333
#> 3   control    3      6          4         2    0.3333333
#> 4   control    4      6          5         1    0.1666667
#> 5   treated    1      6          5         1    0.1666667
#> 6   treated    2      6          3         3    0.5000000
#> 7   treated    3      6          4         2    0.3333333
#> 8   treated    4      6          3         3    0.5000000
#> 
#> $cell_layout
#> $cell_layout$expected
#> [1] 8
#> 
#> $cell_layout$observed
#> [1] 8
#> 
#> $cell_layout$duplicate
#> [1] TRUE
#> 
#> $cell_layout$levels
#> treatment      time 
#>         2         4 
#> 
#> $cell_layout$n_cells_without_response
#> [1] 0
#> 
#> 
#> attr(,"class")
#> [1] "agri_missing_report"

# Example 2
x<-simulate_agri("repeated_missing",missing_rate=.25);
agri_missing_report(x,"height","subject","time")
#> $response
#> [1] "height"
#> 
#> $n_rows
#> [1] 48
#> 
#> $n_missing
#> [1] 17
#> 
#> $missing_rate
#> [1] 0.3541667
#> 
#> $missing_rows
#>  [1] 10 13 14 15 20 23 25 26 28 29 30 33 34 39 40 43 48
#> 
#> $n_expected
#> [1] 48
#> 
#> $n_absent_rows
#> [1] 0
#> 
#> $n_missing_total
#> [1] 17
#> 
#> $missing_rate_total
#> [1] 0.3541667
#> 
#> $assumption_note
#> [1] "The missingness mechanism cannot be established from observed data alone. MCAR/MAR/MNAR assumptions require scientific justification and sensitivity analysis."
#> 
#> $repeated
#> $repeated$n_subjects
#> [1] 12
#> 
#> $repeated$n_expected
#> [1] 48
#> 
#> $repeated$n_absent_rows
#> [1] 0
#> 
#> $repeated$n_missing_total
#> [1] 17
#> 
#> $repeated$missing_rate_total
#> [1] 0.3541667
#> 
#> $repeated$absent_matrix
#>        1     2     3     4
#> 1  FALSE FALSE FALSE FALSE
#> 2  FALSE FALSE FALSE FALSE
#> 3  FALSE FALSE FALSE FALSE
#> 4  FALSE FALSE FALSE FALSE
#> 5  FALSE FALSE FALSE FALSE
#> 6  FALSE FALSE FALSE FALSE
#> 7  FALSE FALSE FALSE FALSE
#> 8  FALSE FALSE FALSE FALSE
#> 9  FALSE FALSE FALSE FALSE
#> 10 FALSE FALSE FALSE FALSE
#> 11 FALSE FALSE FALSE FALSE
#> 12 FALSE FALSE FALSE FALSE
#> 
#> $repeated$n_occasions
#> [1] 4
#> 
#> $repeated$complete_subjects
#> [1] 2
#> 
#> $repeated$incomplete_subjects
#> [1] 10
#> 
#> $repeated$subjects_with_no_observed_response
#> [1] 0
#> 
#> $repeated$observed_by_occasion
#> 1 2 3 4 
#> 8 7 8 8 
#> 
#> $repeated$missing_rate_by_occasion
#>         1         2         3         4 
#> 0.3333333 0.4166667 0.3333333 0.3333333 
#> 
#> $repeated$pattern_counts
#> patterns
#> 0011 1101 1110 1111 0001 0010 1011 1100 
#>    2    2    2    2    1    1    1    1 
#> 
#> $repeated$monotone_subjects
#> [1] 5
#> 
#> $repeated$nonmonotone_subjects
#> [1] 7
#> 
#> $repeated$observation_matrix
#>        1     2     3     4
#> 1   TRUE  TRUE  TRUE  TRUE
#> 2   TRUE  TRUE  TRUE  TRUE
#> 3   TRUE FALSE  TRUE  TRUE
#> 4  FALSE FALSE FALSE  TRUE
#> 5   TRUE  TRUE  TRUE FALSE
#> 6   TRUE  TRUE FALSE  TRUE
#> 7  FALSE FALSE  TRUE FALSE
#> 8  FALSE FALSE  TRUE  TRUE
#> 9  FALSE FALSE  TRUE  TRUE
#> 10  TRUE  TRUE FALSE FALSE
#> 11  TRUE  TRUE FALSE  TRUE
#> 12  TRUE  TRUE  TRUE FALSE
#> 
#> 
#> attr(,"class")
#> [1] "agri_missing_report"

# Example 3
x<-simulate_agri("crd"); x$yield[1:2]<-NA; agri_missing_report(x,"yield")
#> $response
#> [1] "yield"
#> 
#> $n_rows
#> [1] 24
#> 
#> $n_missing
#> [1] 2
#> 
#> $missing_rate
#> [1] 0.08333333
#> 
#> $missing_rows
#> [1] 1 2
#> 
#> $n_expected
#> [1] 24
#> 
#> $n_absent_rows
#> [1] 0
#> 
#> $n_missing_total
#> [1] 2
#> 
#> $missing_rate_total
#> [1] 0.08333333
#> 
#> $assumption_note
#> [1] "The missingness mechanism cannot be established from observed data alone. MCAR/MAR/MNAR assumptions require scientific justification and sensitivity analysis."
#> 
#> attr(,"class")
#> [1] "agri_missing_report"
```
