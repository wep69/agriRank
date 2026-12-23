# Column names used inside ggplot2 aesthetics are evaluated in the data mask,
# not in the package namespace. Declaring them keeps `R CMD check` accurate
# about which symbols are genuinely undefined.
utils::globalVariables(c(
  ".a", ".annot", ".b", ".cell", ".g", ".in_set", ".lab", ".label", ".median", ".x", ".y",
  "colour", "estimate", "factor", "index", "is_reference", "method", "panel", "probability",
  "root_abs", "sample", "term", "theoretical", "value",
  "contrast", "derivative", "difference", "estimate", "fit", "fitted",
  "lower", "median", "missing_rate", "n", "occasion", "residual", "status",
  "relative_marginal_effect",
  "to", "upper", "x", "x1", "x2", "y",
  # SiZer map and stability figures
  "bandwidth", "share", "state",
  # optimum-test figures
  "g", "xend", "yend",
  # ranking figures
  "a", "b"
))

utils::globalVariables(c(".facet","q1","q3"))

utils::globalVariables(c("utility",".decision"))

utils::globalVariables(c("replicate",".warning"))
