## Test environments

* Local: Windows 11 x64, R 4.6.2 (2026-10-29 ucrt), x86_64-w64-mingw32, Rtools 45
* win-builder: R-oldrelease (R 4.5.3, 2026-03-11), R-devel (R Under development 2026-12-21 r91136), R-release

## R CMD check results

Local `R CMD check --as-cran` on the final source: 0 errors, 0 warnings, 1 NOTE.

```
* checking CRAN incoming feasibility ... NOTE
Maintainer: 'Walter Esfrain Pereira <walterufpb@yahoo.com.br>'

New submission

Version contains large components (0.99.0.9007)
```

This NOTE comes from CRAN incoming feasibility checks for a new submission whose
development version is 0.99.0.9007 (the protocol keeps this development version
until release). The local machine has no `aspell` installation, so the
DESCRIPTION spell check is exercised on win-builder.

Win-builder results for an earlier build of this revision identified two
actionable notes:

1. DESCRIPTION spelling (R-oldrelease and R-devel): six terms were flagged
   (Amro, Conover, Konietschke, Pauly, Plotly, ggplot). In the current revision
   the Description no longer includes those author names (the method reference
   remains in the Rd documentation) and package names are quoted
   ('ggplot2' and 'plotly').
2. Examples over 10 s on R-oldrelease: `agri_np_multiresponse` (14.26 s),
   `np_splitsplit` (11.34 s), `agri_np_conformal` (10.20 s) and
   `agri_np_impute` (10.14 s). The examples now use smaller bootstrap counts
   for illustration or `\dontrun` for the slow ART demonstration, and run in
   <= 2.7 s each locally.

The corrected tarball (SHA-256 aa2282b1...) was uploaded to win-builder and all
three platforms returned Status: 1 NOTE, solely from CRAN incoming feasibility
(new submission and large version components):

* R-release (R 4.6.2): examples [109s] OK, tests [84s] OK, vignette rebuild
  [255s] OK.
* R-oldrelease (R 4.5.3): examples [225s] OK, tests [182s] OK, vignette rebuild
  [571s] OK.
* R-devel (R Under development 2026-12-21): examples [106s] OK, tests [75s] OK,
  vignette rebuild [248s] OK.

No spelling NOTE and no example-timing NOTE remained on any of the three
platforms. After that submission, two `eval=FALSE` example chunks in the
vignettes were corrected (`agri_save_figure()` now uses `layout =` instead of
the non-existent `width = "one_column"`, and the conformal starter example
passes `newdata = mydata`). No R code, API, test or executed example changed;
the current locally validated tarball (SHA-256 3127d8de...) passed local
`R CMD check --as-cran` with 0 errors, 0 warnings and the same single CRAN
incoming NOTE, and has not yet been submitted to win-builder.

## Additional information

* All suggested packages needed by examples, tests and vignettes were installed,
  so no example or test was skipped.
* Test suite (testthat, NOT_CRAN=true): 94 files, 343 tests, 2,126 passing
  expectations, 0 failures, 0 errors, 0 skips; 41 expected diagnostics from
  small-bootstrap and singular-fit tests (no failures).
* All 25 vignettes are built and executed during `R CMD check`.
* The package has no compiled code and no external system requirements.

## Downstream dependencies

None. This is a new submission.
