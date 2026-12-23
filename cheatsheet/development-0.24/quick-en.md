# agriRank | Development quick reference

**0.24.0.9005 · examples not executed in this review**

| Goal | Function |
|---|---|
| Declare CRD/RCBD | `np_crd`, `np_rcbd`, `agri_design` |
| Test interaction | `np_factorial`, `agri_interaction` |
| Estimate effects | `agri_effects`, `agri_effect_bootstrap` |
| Conditional comparisons | `agri_factorial_pairs`, `agri_factorial_cld` |
| Fit dose response | `agri_np_regression`, `agri_np_plateau`, `agri_np_dose_growth` |
| Uncertainty | `agri_np_bootstrap`, `agri_boot_interval` |
| Decisions | `agri_dose_decision`, `agri_np_optimum_set` |
| Present | `agri_comparison_table`, `agri_factorial_plot` |
| Export | `agri_export_table`, `agri_save_plot` |

**Resampling unit:** CRD: independent plot; RCBD: complete block; longitudinal: subject; multi-environment: observed or population target. BCa requires appropriate jackknife estimates; studentization requires replicate-specific standard errors.

**Three alphabets:** a, b, c: first factor; A, B, C: second; α, β, γ: third. Condition on the remaining factors. Shared letters do not demonstrate equivalence. Prefer curves and trend contrasts for quantitative gradients.

**Checklist:** design, estimand, scale, missingness, multiplicity, intervals, successful replicates, seed, diagnostics and feasible support. Preserve RDS, data and code. Calibration of exploratory methods remains pending.
