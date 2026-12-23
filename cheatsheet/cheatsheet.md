---
title: "agriRank 0.99.0.9007 — Cheatsheet of exported functions"
subtitle: "122 exports | GPL-3 | R >= 4.1.0 | remotes::install_github(\"wep69/agriRank\")"
geometry: margin=1.4cm
fontsize: 9pt
---

## 01 Overview and design declaration

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `agri_design` | Declare an agricultural experimental design | `agri_design(formula, data, design = c("crd", "rcbd", "factorial", "split_plot", "split_split", "strip_plot", "repeated", "longitudinal", "multienv"...` |
| `validate_agri_design` | Validate an agricultural experimental design | `validate_agri_design(x, error = TRUE)` |
| `design_summary` | Summarize a declared agricultural design | `design_summary(x)` |
| `agri_methods` | List available inferential domains and engines | `agri_methods()` |
| `agri_rank` | Fit design-aware rank-based or permutation inference | `agri_rank(design, method = "auto", response = NULL, estimand = c("relative_effect", "distribution", "location_shift")` |
| `simulate_agri` | Simulate representative agricultural experiments | `simulate_agri( design = c("crd", "rcbd", "factorial", "split_plot", "split_split", "strip_plot", "repeated", "repeated_missing", "multienv", "dose_...` |

## 02 CRD, RCBD and factorial basics

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `np_crd` | Analyze a completely randomized design | `np_crd(formula, data, method = "auto", ...)` |
| `np_rcbd` | Analyze a randomized complete block design | `np_rcbd(formula, data, block, method = "auto", ...)` |
| `np_factorial` | Analyze a nonparametric factorial experiment | `np_factorial(formula, data, block = NULL, method = "auto", ...)` |
| `agri_trend` | Test an ordered treatment trend | `agri_trend(design, treatment = NULL, scores = NULL, B = 4999, seed = 1)` |
| `agri_ancova` | Fit a permutation ANCOVA adapter | `agri_ancova(formula, data, covariates, block = NULL, nperm = 4999, seed = 1, rank_response = TRUE, np = NULL, ...)` |
| `agri_power` | Estimate power by simulation | `agri_power(generator, analyzer, nsim = 1000, alpha = 0.05, seed = 1)` |

## 03 Hierarchical, multi-environment, multivariate

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `np_splitplot` | Analyze a split-plot experiment | `np_splitplot(formula, data, block, whole_plot, subplot, method = "auto", ...)` |
| `np_splitsplit` | Design-aware nonparametric split-split-plot workflow | `np_splitsplit(formula, data, block, whole_plot, subplot, subsubplot, method = "auto", ...)` |
| `np_stripplot` | Design-aware nonparametric strip-plot workflow | `np_stripplot(formula, data, block, strip_a, strip_b, method = "auto", ...)` |
| `agri_multienv` | Analyze multi-environment treatment data with enforced environment structure | `agri_multienv(formula, data, environment, block = NULL, method = "auto", environment_interaction = TRUE, ...)` |
| `agri_multivariate` | Integrated multivariate resampling inference | `agri_multivariate(formula, data, subject = NULL, within = NULL, block = NULL, resampling = "WildBS", iter = 4999, seed = 1, ...)` |
| `agri_batch` | Analyze multiple responses under one design | `agri_batch(design, responses = NULL, method = "auto", adjust_across = c("none", "BH", "holm")` |

## 04 Repeated measures and missing data

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `np_repeated` | Analyze repeated measurements | `np_repeated(formula, data, subject, within, block = NULL, method = "auto", ...)` |
| `agri_repeated` | Analyze repeated measurements with explicit backend selection | `agri_repeated(design, backend = c("auto", "native_wild", "nparLD", "MANOVA.RM", "permuco")` |
| `agri_missing_report` | Characterize missing response observations | `agri_missing_report(x, response = NULL, subject = NULL, within = NULL)` |
| `agri_missing_sensitivity` | Compare all-available and complete-subject repeated analyses | `agri_missing_sensitivity(x, B = 999, seed = 1, statistic = "ATS")` |
| `incomplete_wild_rank_test` | Wild-bootstrap rank inference for incomplete repeated measurements | `incomplete_wild_rank_test(design, response = NULL, B = 1999, statistic = c("ATS", "WTS", "MATS")` |
| `agri_repeated_bootstrap` | Subject bootstrap for complete repeated measurements | `agri_repeated_bootstrap(data, response, subject, time, between = NULL, B = 1999L, level = .95, seed = 1, parallel = FALSE, min_valid = .8, keep_rep...` |

## 05 Effects, contrasts, pairs and letters

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `agri_effects` | Extract treatment effect summaries | `agri_effects(x, ci = FALSE, level = 0.95, B = if (ci)` |
| `agri_p` | Extract the omnibus p-values of a fit | `agri_p(x, which = c("primary", "parametric")` |
| `agri_contrast` | Test user-defined contrasts | `agri_contrast(x, C, labels = NULL, B = NULL, seed = NULL, adjust = "holm", level = 0.95)` |
| `agri_pairs` | Compute pairwise treatment comparisons | `agri_pairs( x, by = NULL, factor = NULL, method = c("wilcoxon", "conover")` |
| `agri_cld` | Create a compact letter display | `agri_cld(x, method = c("wilcoxon", "conover")` |
| `agri_conover` | Design-aware Conover all-pairs comparisons | `agri_conover( x, by = NULL, factor = NULL, adjust = "holm", cld = FALSE, alpha = 0.05 )` |

## 06 Directional factorial inference

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `agri_factorial_pairs` | Directional factorial pairwise comparisons | `agri_factorial_pairs(x, factors = NULL, method = c("auto", "wilcoxon", "artc")` |
| `agri_interaction` | Factorial differences of differences | `agri_interaction(x, factors = NULL, B = NULL, seed = NULL, adjust = "holm", level = .95)` |
| `agri_factorial_cld` | Directional compact letters for categorical factorials | `agri_factorial_cld(x,method=c("auto","wilcoxon","artc")` |
| `agri_equivalence` | Exploratory superiority-margin tests | `agri_equivalence(x, reference, lower = NULL, upper = NULL, factor = NULL, by = NULL, type = c("equivalence", "noninferiority", "nonsuperiority")` |
| `agri_sensitivity` | Compare admissible inferential paradigms | `agri_sensitivity(x, methods = c("primary", "ART", "permuco")` |
| `agri_rankings` | Within-block rankings and the on-farm ranking bridge | `agri_rankings(formula, data, block, direction = c("higher_is_better", "lower_is_better")` |

## 07 Bootstrap for effects and designs

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `agri_boot_interval` | Pointwise bootstrap intervals from supplied statistics | `agri_boot_interval(point, draws, level = .95, method = c("percentile", "basic", "normal", "bca", "studentized")` |
| `agri_effect_bootstrap` | Joint bootstrap for empirical relative effects and contrasts | `agri_effect_bootstrap(x, C = NULL, estimand = c("weighted", "unweighted")` |
| `agri_factorial_bootstrap` | Joint bootstrap for directional simple factorial contrasts | `agri_factorial_bootstrap(x, factors = NULL, estimand = c("unweighted", "weighted")` |
| `agri_hierarchy_bootstrap` | Whole-block bootstrap for complete hierarchical factorial trials | `agri_hierarchy_bootstrap(data, response, block, factors, B = 1999L, level = .95, seed = 1, parallel = FALSE, min_valid = .8, keep_replicates = FALSE)` |
| `agri_rankings_bootstrap` | Bootstrap stability of within-block rankings | `agri_rankings_bootstrap(x, B = 1999L, level = .95, seed = 1, parallel = FALSE, min_valid = .8, keep_replicates = FALSE)` |
| `agri_multienv_bootstrap` | Equal-environment relative-effect bootstrap | `agri_multienv_bootstrap(data, response, environment, block, factors, scope = c("observed", "population")` |

## 08 Bootstrap for curves and optima

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `agri_multivariate_bootstrap` | Joint bootstrap of multivariate rank effects | `agri_multivariate_bootstrap(data, responses, factors, block = NULL, simultaneous = FALSE, B = 1999L, level = .95, seed = 1, parallel = FALSE, min_v...` |
| `agri_tte_bootstrap` | Bootstrap cumulative germination or emergence at common inspections | `agri_tte_bootstrap(data, count, start, end, unit, by = NULL, B = 1999L, level = .95, seed = 1, parallel = FALSE, min_valid = .8, keep_replicates = ...` |
| `agri_np_derivative_bootstrap` | Bootstrap finite-difference derivatives using paired predictions from the same refit | `agri_np_derivative_bootstrap(object, predictor = NULL, n = 100L, fixed = list()` |
| `agri_np_optimum_set` | Candidate set for agronomic, economic or integer optima by simultaneous band inversion on a fixed feasible grid | `agri_np_optimum_set(object, newdata, objective = c("max", "min")` |
| `agri_np_boot_impute` | Bootstrap followed by multiple imputation of incomplete independent observations | `agri_np_boot_impute(formula, data, newdata, method = "gam", m = 5L, mice_method = "pmm", B = 999L, level = .95, seed = 1, parallel = FALSE, min_val...` |
| `agri_np_bootstrap` | Cluster-aware bootstrap confidence bands for agronomic regression | `agri_np_bootstrap(object, newdata = NULL, predictor = NULL, B = 499L, level = 0.95, seed = 1, cluster = NULL, n = 200L, fixed = list()` |

## 09 Nonparametric regression core

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `agri_np_regression` | Fit nonparametric and semiparametric regression models for agronomic data | `agri_np_regression(formula, data = NULL, method = c("auto", "theil_sen", "siegel", "quantile", "loess", "smoothing_spline", "kernel", "gam", "scam"...` |
| `agri_np_predict` | Predict from an agriRank nonparametric regression | `agri_np_predict(object, newdata = NULL, interval = c("none", "confidence", "prediction")` |
| `agri_np_diagnostics` | Diagnostics for nonparametric regression | `agri_np_diagnostics(object, cv = FALSE, kfold = 5L, seed = 1, cv_scope = c("within_block", "new_block")` |
| `agri_np_compare` | Cross-validated comparison of agronomic regression engines | `agri_np_compare(formula, data, methods = c("smoothing_spline", "loess", "kernel", "gam")` |
| `agri_np_curves` | Overlay the fitted curves of several regression engines | `agri_np_curves( formula, data, methods = c("smoothing_spline", "loess", "gam")` |
| `agri_rank_linear` | Rank-based linear regression | `agri_rank_linear(formula, data)` |

## 10 Derivatives and optima

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `agri_np_derivative` | Estimate the derivative of a fitted agronomic response curve | `agri_np_derivative(object, predictor = NULL, n = 200L, fixed = list()` |
| `agri_np_optimum` | Locate a descriptive optimum on a fitted nonparametric curve | `agri_np_optimum(object, predictor = NULL, objective = c("max", "min")` |
| `agri_np_optimum_economic` | Economic optimum of a fitted response curve | `agri_np_optimum_economic(object, price_ratio, by = NULL, B = 999L, level = 0.95, seed = 1, n = 200L, fixed = list()` |
| `agri_np_optimum_surface` | Joint optimum of a response surface in two predictors | `agri_np_optimum_surface(object, predictors = NULL, objective = c("max", "min")` |
| `agri_np_optimum_test` | Confidence interval and tests for the location of an optimum | `agri_np_optimum_test(object, by = NULL, objective = c("max", "min")` |
| `agri_dose_decision` | Finite-grid agronomic and economic decisions for nonlinear dose fits | `agri_dose_decision(object,doses=NULL,price_ratios=c(agronomic=0)` |

## 11 Shape, effect and specification tests

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `agri_np_effect_test` | Does a predictor earn its place in the model | `agri_np_effect_test(object, terms = NULL, B = 999L, seed = 1, cluster = NULL, adjust = c("holm", "none", "BH", "bonferroni", "hochberg", "hommel", ...` |
| `agri_np_shape_test` | Is a declared shape compatible with the data | `agri_np_shape_test(object, shape = NULL, free_method = "gam", B = 999L, seed = 1, cluster = NULL, parallel = FALSE)` |
| `agri_np_significance` | Test predictor significance in mixed-data kernel regression | `agri_np_significance( object, variables = NULL, joint = FALSE, B = 399L, boot_method = c("wild-rademacher", "wild", "iid", "pairwise")` |
| `agri_np_specification` | Test a prespecified Gaussian regression against a nonparametric alternative | `agri_np_specification( model, data = NULL, B = 399L, distribution = c("bootstrap", "asymptotic")` |
| `agri_np_sizer` | Significant zero crossings of the derivative | `agri_np_sizer( object, y = NULL, predictor = NULL, bandwidths = NULL, n_grid = 41L, derivative = 1L, reference_bandwidth = NULL )` |
| `agri_np_significant_slope` | Significant zero crossings of the derivative | `agri_np_significant_slope(object, stability = 0.8, ...)` |

## 12 Longitudinal, multiresponse and quantiles

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `agri_np_longitudinal` | Regression along a gradient measured repeatedly on the same units | `agri_np_longitudinal(formula, data, subject, time, time_effect = c("smooth", "varying")` |
| `agri_np_multiresponse` | Several responses to one gradient, with a joint region for their optima | `agri_np_multiresponse(formula, data, block = NULL, objective = "max", B = 499L, level = 0.95, seed = 1, n = 100L, method = "gam", cluster = NULL, p...` |
| `agri_np_impute` | Multiple imputation for a regression with missing plots | `agri_np_impute(formula, data, block = NULL, m = 5L, B = 199L, level = 0.95, seed = 1, n = 100L, method = "gam", mice_method = "pmm", parallel = FAL...` |
| `agri_np_quantile_curves` | Smooth conditional quantile curves | `agri_np_quantile_curves(formula, data = NULL, quantiles = c(0.1, 0.25, 0.5, 0.75, 0.9)` |
| `agri_np_nonlinear_quantile` | Nonlinear conditional quantile regression | `agri_np_nonlinear_quantile(formula,data,start,tau=.5)` |
| `agri_np_group_curves` | Conditional curves and pairwise contrasts on common support | `agri_np_group_curves(object,predictor,group,fixed=list()` |

## 13 Integer-support decisions

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `agri_integer_predict` | Predict on an admissible integer decision support | `agri_integer_predict(object, support = NULL, fixed = list()` |
| `agri_integer_difference` | Finite differences for integer-valued agronomic decisions | `agri_integer_difference(object, order = 1L, fixed = list()` |
| `agri_integer_optimum` | Maximum or minimum on an integer decision support | `agri_integer_optimum(object, objective = c("max", "min")` |
| `agri_integer_efficiency` | Discrete fitted-response and marginal-efficiency table | `agri_integer_efficiency(object, fixed = list()` |
| `agri_integer_threshold` | Practical thresholds on an integer agronomic support | `agri_integer_threshold(object, criterion = c("fraction_of_maximum", "gain_from_baseline", "marginal_gain")` |
| `agri_integer_bootstrap` | Bootstrap distribution of an integer optimum | `agri_integer_bootstrap(object, objective = c("max", "min")` |
| `agri_integer_confset` | Bootstrap confidence set for an integer optimum | `agri_integer_confset(bootstrap, level = 0.95)` |

## 14 Dose, growth, plateau and surfaces

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `agri_np_plateau` | Increasing linear and quadratic plateau dose-response models | `agri_np_plateau(formula, data, model=c("linear_plateau","quadratic_plateau")` |
| `agri_np_dose_growth` | Increasing dose-response and growth curves | `agri_np_dose_growth(formula,data,model=c("mitscherlich","emax", "log_logistic","logistic","gompertz","richards")` |
| `agri_np_surface_candidates` | Agronomic and economic surface optimization on feasible grids | `agri_np_surface_candidates(object,predictors,fixed=list()` |
| `agri_reg_correlated` | Gaussian regression with temporal or spatial residual correlation | `agri_reg_correlated(formula,data, correlation=c("continuous_ar1","spatial_exponential")` |
| `agri_np_block_effects` | Fixed and shrunk block effects side by side | `agri_np_block_effects(object, compare = TRUE)` |
| `agri_np_levels` | Response summaries at each level of the qualitative predictors | `agri_np_levels( object, level = 0.95, B = 499L, seed = 1, bootstrap = NULL, cluster = NULL, fixed = list()` |

## 15 Conformal, diagnostics and time-to-event

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `agri_np_conformal` | Distribution-free prediction intervals by split conformal inference | `agri_np_conformal( object, newdata = NULL, level = 0.95, split_by = NULL, scope = c("within_block", "new_block")` |
| `agri_np_coverage` | Distribution-free prediction intervals by split conformal inference | `agri_np_coverage(object, data = NULL, ...)` |
| `agri_np_simdiag` | Simulation-based quantile residuals | `agri_np_simdiag(object, nsim = 250L, seed = 1, engine = c("auto", "agriRank")` |
| `agri_np_timetoevent` | Nonparametric time-to-event analysis for germination and emergence | `agri_np_timetoevent(formula, data, by = NULL, units = NULL, probs = c(0.1, 0.5, 0.9)` |
| `agri_np_forest` | Forest plot of bootstrap intervals for regression coefficients | `agri_np_forest( object, bootstrap = NULL, B = 499L, level = 0.95, seed = 1, cluster = NULL, by_factor = TRUE, include_intercept = FALSE, palette = ...` |
| `agri_format_ci` | Format a coefficient and its confidence interval for manuscript text | `agri_format_ci(estimate, lower, upper, digits = 2, sep = "; ")` |

## 16 Tidy outputs, reports and export

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `agri_tidy` | Tidy an agriRank fit into a data frame | `agri_tidy(x, ...)` |
| `agri_glance` | Tidy an agriRank fit into a data frame | `agri_glance(x, ...)` |
| `agri_augment` | Tidy an agriRank fit into a data frame | `agri_augment(x, ...)` |
| `agri_report` | Generate a reproducible agriRank analysis report | `agri_report( x, file = NULL, format = c("md", "qmd", "html", "docx", "pdf")` |
| `agri_dashboard` | Generate a self-contained Quarto dashboard source | `agri_dashboard( x, file = tempfile("agriRank-dashboard-", fileext = ".qmd")` |
| `export_results` | Export an agriRank analysis bundle | `export_results(x, file = "agriRank-results.rds")` |

## 17 Core graphics

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `agri_plot` | Create publication-oriented ggplot graphics | `agri_plot(x, type = c("data", "effects", "interaction", "missing", "contrasts")` |
| `agri_interactive` | Convert an agriRank plot to Plotly | `agri_interactive(x, type = "data", ...)` |
| `agri_np_plot` | Scientific ggplot2 graphics for nonparametric regression | `agri_np_plot( object, type = c("fit", "residuals", "derivative", "surface", "qq", "scale_location", "order", "efficiency", "difference", "levels", ...` |
| `agri_np_interactive` | Interactive Plotly graphics for agronomic nonparametric regression | `agri_np_interactive(object, type = c("fit", "residuals", "derivative", "surface")` |
| `agri_theme` | Journal-oriented graphics: theme and archival export | `agri_theme(base_size = 14, legend_position = "right")` |
| `agri_save_figure` | Journal-oriented graphics: theme and archival export | `agri_save_figure( plot, file, layout = c("custom", "column", "middle", "full")` |

## 18 Publication figures

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `agri_distribution_plot` | Observed distributions | `agri_distribution_plot(data, response, group, facet = NULL, style = c("box", "violin", "points")` |
| `agri_factorial_plot` | Factorial interaction figures | `agri_factorial_plot(x, response_unit = NULL, letters = c("all", "first", "second", "third", "none")` |
| `agri_effect_plot` | Effect and contrast figures | `agri_effect_plot(data, label = "target", reference = NULL, interval_label, estimate_unit = NULL, family = NULL, letters = NULL)` |
| `agri_regression_plot` | Stored regression curves | `agri_regression_plot(x, predictor = NULL, group = NULL, observed = NULL, response = NULL, predictor_unit = NULL, response_unit = NULL, interval_lab...` |
| `agri_derivative_plot` | Plot stored derivatives | `agri_derivative_plot(x, predictor, predictor_unit = NULL, derivative_unit = NULL, interval_label = NULL)` |
| `agri_decision_plot` | Plot stored finite-grid decisions | `agri_decision_plot(x, predictors, units = NULL, utility_unit = NULL, interval_label = NULL)` |
| `agri_bootstrap_plot` | Plot stored bootstrap diagnostics | `agri_bootstrap_plot(x, what = c("status", "sequence", "distribution")` |
| `agri_save_plot` | Save publication figures | `agri_save_plot(plot, file, width = 180, height = 120, units = c("mm", "cm", "in")` |

## 19 Publication tables

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `agri_table` | Create standardized agriRank analysis tables | `agri_table( x, what = c("omnibus", "effects", "pairs", "missing", "metrics", "coefficients", "levels", "predictions", "derivative", "optimum", "int...` |
| `agri_publication_table` | Preserve numerical results in an editorial table | `agri_publication_table(data, caption = "", units = NULL, notes = character()` |
| `agri_descriptive_table` | Observed descriptive statistics by experimental group | `agri_descriptive_table(data, response, by = character()` |
| `agri_omnibus_table` | Editorial omnibus experimental tests | `agri_omnibus_table(x, digits = 3L, decimal_mark = ".", p_digits = 3L)` |
| `agri_comparison_table` | Editorial contrasts and directional letters | `agri_comparison_table(x, layout = c("long", "wide")` |
| `agri_regression_table` | Editorial regression summaries | `agri_regression_table(x, what = c("metrics", "predictions", "coefficients", "curve", "optimum", "diagnostics")` |
| `agri_bootstrap_table` | Editorial bootstrap intervals and diagnostics | `agri_bootstrap_table(x, what = c("intervals", "summary", "replications")` |
| `agri_export_table` | Export publication tables | `agri_export_table(x, file, overwrite = FALSE)` |

## 20 Directional letters and declared limits

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `agri_cld_table` | Format directional letter tables | `agri_cld_table(x,digits=2L,layout=c("long","wide")` |
| `agri_cld_plot` | Plot directional letter results | `agri_cld_plot(x,ylab=NULL)` |
| `agri_np_curve_cld` | Exploratory directional letters at selected regression grid points | `agri_np_curve_cld(object,predictor,group,fixed=list()` |

Declared limits: `native_wild` backend is EXPERIMENTAL; validation-plan gates are pending, not completed evidence; README examples 2-4 need Suggests (rankFD, mgcv, permuco); MCAR/MAR missingness is a scientific assumption.