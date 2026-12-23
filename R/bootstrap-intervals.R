# Rows are estimands, columns are jointly valid replicates. Retain the legacy
# type-7 quantile convention; no automatic truncation to parameter bounds.
.agri_boot_ci <- function(point, draws, level = .95, method = "percentile") {
  if (!is.numeric(point) || !length(point) || any(!is.finite(point)) ||
      !is.matrix(draws) || !is.numeric(draws) || nrow(draws) != length(point) || any(!is.finite(draws)))
    .agri_stop("Expected finite point estimates and a finite target-by-replicate matrix.")
  .agri_boot_validate(ncol(draws), level)
  method <- match.arg(method, c("percentile", "basic", "normal"))
  alpha <- (1-level)/2
  q <- t(apply(draws, 1L, stats::quantile, probs = c(alpha, 1-alpha), names = FALSE, type = 7))
  se <- apply(draws, 1L, stats::sd)
  bias <- rowMeans(draws)-point
  lower <- q[,1L]; upper <- q[,2L]
  if (method == "basic") {
    lower <- 2*point-q[,2L]; upper <- 2*point-q[,1L]
  } else if (method == "normal") {
    center <- point-bias; crit <- stats::qnorm(1-alpha)
    lower <- center-crit*se; upper <- center+crit*se
  }
  if (any(!is.finite(c(lower,upper,se,bias)))) .agri_stop("Non-finite bootstrap interval summary.")
  list(lower = as.numeric(lower), upper = as.numeric(upper), se = as.numeric(se),
       bias = as.numeric(bias), method = method, B_valid = ncol(draws),
       level = level, quantile_type = 7L)
}
