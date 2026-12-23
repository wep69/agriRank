# Common replicate ledger: status is not a convergence certificate.
.agri_boot_attempt <- function(fun, stage = "statistic") {
  notes <- character()
  result <- tryCatch(withCallingHandlers(
    list(value = fun(), status = "valid", reason = ""),
    warning = function(w) {
      notes <<- c(notes, conditionMessage(w))
      invokeRestart("muffleWarning")
    }), error = function(e) list(value = NULL, status = stage, reason = conditionMessage(e)))
  result$warnings <- paste(unique(notes), collapse = " | ")
  result
}

.agri_boot_collect <- function(res, p, min_valid = NULL) {
  B <- length(res)
  .agri_boot_validate(B, min_valid = min_valid)
  draws <- matrix(NA_real_, p, B)
  for (b in seq_len(B)) {
    if (identical(res[[b]]$status, "valid")) {
      v <- res[[b]]$value
      if (!is.numeric(v) || length(v) != p || any(!is.finite(v))) {
        res[[b]]$status <- "target"
        res[[b]]$reason <- "Non-finite or misaligned bootstrap target."
      } else draws[, b] <- as.numeric(v)
    }
  }
  ledger <- data.frame(replicate = seq_len(B),
    status = vapply(res, `[[`, character(1), "status"),
    reason = vapply(res, `[[`, character(1), "reason"),
    warnings = vapply(res, `[[`, character(1), "warnings"), stringsAsFactors = FALSE)
  valid <- ledger$status == "valid"
  n <- sum(valid)
  if (n < 2L) .agri_stop("Fewer than two complete bootstrap targets; no interval can be computed.")
  if (!is.null(min_valid) && n/B < min_valid)
    .agri_stop(sprintf("Bootstrap valid fraction %.3f is below min_valid %.3f.", n/B, min_valid))
  if (n < B) .agri_warn(sprintf("Only %d of %d bootstrap replicates are valid; inference is conditional on successful refits and may be unreliable.", n, B))
  if (any(nzchar(ledger$warnings))) .agri_warn(sprintf("Bootstrap recorded warnings in %d replicates; inspect the diagnostics ledger.", sum(nzchar(ledger$warnings))))
  list(draws = draws, valid = valid, ledger = ledger, successful = n, failures = B-n,
       summary = list(B_requested = B, B_valid = n, valid_fraction = n/B,
         warnings = sum(nzchar(ledger$warnings)), failures_by_stage = table(ledger$status[!valid]),
         convergence = "explicit engine flags checked where available; finite target alone is not certification"))
}

.agri_boot_check_refit <- function(object) {
  # mgcv::gam has an explicit IRLS convergence flag. Do not infer convergence
  # for other engines from warning text or from a finite prediction alone.
  eng <- object$engine
  if (object$method %in% c("gam","scam","smooth_quantile") && is.list(eng) && isFALSE(eng$converged))
    .agri_stop("Additive engine explicitly reports nonconvergence.")
  invisible(TRUE)
}
