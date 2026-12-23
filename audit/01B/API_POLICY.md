# API policy | 01B

Baseline: 0.14.1.9002, frozen in 0.14.1.9003. All 80 exports and 51 registered S3 methods are included, with argument order and defaults. The frozen signatures are lexical; the R verifier checks actual formals. Documentation excerpts are evidence of the existing documented interface, not evidence of correct computation. The critical return contracts describe minimum names/classes, not an exhaustive set of backend-specific fields.

- Preserve exported names, positional and named argument semantics, defaults, dispatch, and existing fields and attributes unless a reviewed change is necessary. New arguments should be optional and avoid shifting existing positional arguments.
- New exports and S3 methods require an explicit reviewed API delta, examples, tests, Rd and NEWS. The strict comparator fails on additions too; do not overwrite the baseline to silence failures.
- For corrected statistical estimands or invalid designs, correctness takes precedence over preserving erroneous results. Record old/new definitions, assumptions, migration guidance, and independent validation. Do not silently retain invalid inference or relabel old estimates.
- Deprecation requires an explicit replacement, versioned notice, compatibility wrapper where scientifically safe, and removal schedule. No deprecation is introduced in 01B.
- Maintain numeric results separately from display formatting. Bootstrap B, effective replicates, failures and diagnostics are protected public metadata; optional attributes may legitimately be absent.
- Serialized objects from previous releases require dedicated migration tests before compatibility can be claimed. No blanket compatibility claim is made.

## Local checks

From the package root: `python audit/01B/check_api.py .`; `Rscript audit/01B/check_api.R`; `Rscript -e "testthat::test_local('.', stop_on_failure=TRUE)"`. Then run R CMD build and R CMD check as separate gates. Optional backend tests must be run with their dependencies installed. Static signature equality is not runtime evidence.
