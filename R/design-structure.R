# Internal layout checks. A row is not automatically an experimental unit.
.agri_complete_oneway_block <- function(x, response) {
  if (length(x$block) != 1L || length(x$predictors) != 1L) return(FALSE)
  d <- x$data
  if (anyNA(d[[response]])) return(FALSE)
  b <- droplevels(.safe_factor(d[[x$block]]))
  t <- droplevels(.safe_factor(d[[x$predictors]]))
  nlevels(b) >= 2L && nlevels(t) >= 2L && all(table(b, t) == 1L)
}

.agri_field_design <- function(x) x$design %in% c("crd", "rcbd", "factorial", "split_plot", "split_split", "strip_plot")

# Count observed cells without allocating a Cartesian array.
.agri_cell_layout <- function(data, vars) {
  d <- data[vars]
  d <- d[stats::complete.cases(d), , drop = FALSE]
  levels_n <- vapply(d, function(z) length(unique(z)), integer(1))
  list(expected = prod(as.double(levels_n)), observed = nrow(unique(d)),
       duplicate = anyDuplicated(d) > 0L, levels = levels_n)
}

# True only for a full crossed specification of simple treatment variables.
.agri_full_factorial <- function(x) {
  v <- x$predictors
  t <- stats::terms(x$formula)
  m <- attr(t, "factors")
  if (!length(v) || is.null(m) || !setequal(rownames(m), v)) {
    # terms() may include a zero row for the response.
    if (is.null(m)) return(FALSE)
    m <- m[rowSums(m != 0) > 0, , drop = FALSE]
  }
  if (!setequal(rownames(m), v) || !length(v)) return(FALSE)
  m <- m[v, , drop = FALSE] != 0
  ncol(m) == 2^length(v) - 1 && all(colSums(m) > 0) &&
    !anyDuplicated(as.data.frame(base::t(m)))
}

.agri_factorial_backend_data <- function(x, response, backend) {
  if (length(intersect(x$quantitative, x$predictors)))
    .agri_stop(sprintf("%s requires categorical treatments; use regression or a suitable ANCOVA for quantitative variables.", backend))
  if (!.agri_full_factorial(x))
    .agri_stop(sprintf("%s requires an interaction-containing full factorial formula of simple treatment factors; use permuco for an additive specification when admissible.", backend))
  d <- x$data
  for (v in x$predictors) d[[v]] <- droplevels(.safe_factor(d[[v]]))
  observed <- d[!is.na(d[[response]]), , drop = FALSE]
  layout <- .agri_cell_layout(d, x$predictors)
  observed_layout <- .agri_cell_layout(observed, x$predictors)
  if (any(layout$levels < 2L) || layout$expected != observed_layout$observed)
    .agri_stop(sprintf("%s requires observed responses in every crossed treatment cell and at least two levels per factor.", backend))
  d
}

.agri_nested_layout <- function(x) {
  groups <- switch(x$design,
    split_plot = list(x$whole_plot, x$subplot),
    split_split = list(x$whole_plot, x$subplot, x$subsubplot),
    strip_plot = list(x$strip_a, x$strip_b), NULL)
  if (is.null(groups)) return(NULL)
  vars <- unlist(groups, use.names = FALSE)
  if (anyDuplicated(vars) || !setequal(vars, x$predictors) ||
      length(intersect(vars, x$quantitative)))
    return(list(ok = FALSE, reason = "Each categorical treatment must belong to exactly one declared stratum; no undeclared or quantitative terms are supported."))
  cells <- .agri_cell_layout(x$data, c(x$block, vars))
  if (any(cells$levels < 2L) || cells$duplicate || cells$observed != cells$expected)
    return(list(ok = FALSE, reason = "Nested/strip adapters currently require a complete layout with exactly one row per block-by-treatment cell and at least two levels per variable. Extra physical units and technical replicates cannot be reconstructed from treatment labels."))
  list(ok = TRUE, reason = NULL, cells = cells)
}

# Descriptive replication by environment; no inference or spatial correction.
.agri_environment_layout <- function(x) {
  if (length(x$environment) != 1L) return(NULL)
  d <- x$data
  env <- x$environment[1L]
  trt <- setdiff(x$predictors, env)
  idx <- split(seq_len(nrow(d)), d[[env]], drop = TRUE)
  out <- lapply(names(idx), function(e) {
    z <- d[idx[[e]], , drop = FALSE]
    data.frame(environment = e, n_rows = nrow(z),
      n_blocks = if (length(x$block)) nrow(unique(z[x$block])) else NA_integer_,
      n_treatment_cells = if (length(trt)) nrow(unique(z[trt])) else 1L,
      stringsAsFactors = FALSE)
  })
  if (!length(out)) return(NULL)
  do.call(rbind, out)
}
