# Effects and contrasts ----------------------------------------------------

.pair_effect <- function(x, y, conf.level = 0.95, B = 0, seed = NULL) {
  x <- x[is.finite(x)]; y <- y[is.finite(y)]
  nx <- as.double(length(x)); ny <- as.double(length(y))
  if (!nx || !ny) return(c(A = NA, cliff_delta = NA, hodges_lehmann = NA, lower = NA, upper = NA))
  r <- rank(c(x, y), ties.method = "average")
  U <- sum(r[seq_len(nx)]) - nx * (nx + 1) / 2
  A <- U / (nx * ny)
  diffs_n <- nx * ny
  if (diffs_n <= 1e6) hl <- stats::median(as.vector(outer(x, y, "-"))) else {
    hl <- .seed_eval(seed %||% 1, stats::median(x[sample.int(nx, 2000, TRUE)] - y[sample.int(ny, 2000, TRUE)]))
  }
  lo <- hi <- NA_real_
  if (B > 0) {
    Ab <- .seed_eval(seed %||% 1, replicate(B, {
      xb <- x[sample.int(nx, nx, TRUE)]; yb <- y[sample.int(ny, ny, TRUE)]; rr <- rank(c(xb, yb)); (sum(rr[seq_len(nx)]) - nx*(nx+1)/2)/(nx*ny)
    }))
    al <- 1 - conf.level
    ci <- stats::quantile(Ab, c(al/2, 1-al/2), na.rm = TRUE, names = FALSE)
    lo <- ci[1]; hi <- ci[2]
  }
  c(A = A, cliff_delta = 2*A - 1, hodges_lehmann = hl, lower = lo, upper = hi)
}

# Relative effects against empirical mixtures; half weight for ties.
.rank_superiority <- function(x, y) {
  nx <- as.double(length(x)); ny <- as.double(length(y))
  if (!nx || !ny) return(NA_real_)
  (sum(rank(c(x, y), ties.method = "average")[seq_len(nx)]) - nx*(nx+1)/2)/(nx*ny)
}

.rank_mixture_effects <- function(groups) {
  n <- lengths(groups); k <- length(n)
  if (!k || !sum(n)) return(list(weighted = rep(NA_real_, k), unweighted = rep(NA_real_, k)))
  prob <- matrix(NA_real_, k, k)
  for (i in seq_len(k)) for (j in seq_len(i)) {
    prob[i,j] <- .rank_superiority(groups[[i]], groups[[j]])
    prob[j,i] <- 1 - prob[i,j]
  }
  observed <- n > 0L
  list(weighted = as.numeric(prob[, observed, drop = FALSE] %*% (n[observed]/sum(n))),
       unweighted = if (all(observed)) rowMeans(prob) else rep(NA_real_, k))
}

# Resample complete independent units or complete blocks jointly. No row
# bootstrap for hierarchical, repeated, spatial or incomplete block layouts.
.effect_boot_plan <- function(x, cell) {
  d <- x$design; dat <- d$data; yy <- dat[[x$response]]
  if (!d$design %in% c("crd", "factorial", "rcbd") || length(d$subject) ||
      length(d$environment) || length(intersect(d$quantitative, d$predictors)))
    .agri_stop("Effect bootstrap is not supported for this dependence structure.")
  if (anyNA(cell)) .agri_stop("Missing cell identifiers in effect bootstrap.")
  rows <- split(seq_len(nrow(dat)), cell, drop = TRUE)
  if (!length(rows) || any(vapply(rows, function(i) sum(is.finite(yy[i])), integer(1)) < 2L))
    .agri_stop("Effect bootstrap requires at least two observed units per cell.")
  if (!length(d$block)) {
    if (d$design == "rcbd") .agri_stop("Missing block identifier.")
    if (length(d$id) && anyDuplicated(.interaction_key(dat, d$id)))
      .agri_stop("Effect bootstrap requires independent, unique experimental units.")
    rows <- lapply(rows, function(i) i[is.finite(yy[i])])
    # Preserve the explicit factor-level order of the effect estimand.
    order_rows <- unlist(rows, use.names = FALSE)
    sd <- data.frame(cell = rep(seq_along(rows), lengths(rows)))
    plan <- .agri_boot_plan(sd, "stratified", strata = "cell")
    return(list(groups = lapply(rows, function(i) yy[i]), method = "stratified cases bootstrap",
      draw = function() {
        ii <- .agri_boot_draw(plan)$indices
        unname(split(yy[order_rows[ii]], factor(sd$cell[ii], levels = seq_along(rows))))
      }))
  }
  if (length(d$block) != 1L || any(!is.finite(yy)))
    .agri_stop("Effect block bootstrap requires one complete block stratum without missing responses.")
  block <- .safe_factor(dat[[d$block]])
  if (anyNA(block)) .agri_stop("Missing block identifier.")
  block <- droplevels(block)
  occupancy <- table(block, cell)
  if (nrow(occupancy) < 2L || any(occupancy != 1L))
    .agri_stop("Effect block bootstrap requires a complete unreplicated block layout.")
  mat <- vapply(rows, function(i) yy[i[match(levels(block), as.character(block[i]))]], numeric(nlevels(block)))
  plan <- .agri_boot_plan(data.frame(block = seq_len(nrow(mat))), "cases")
  list(groups = lapply(rows, function(i) yy[i]), method = "complete block bootstrap",
       draw = function() { j <- .agri_boot_draw(plan)$indices; lapply(seq_len(ncol(mat)), function(i) mat[j,i]) })
}

.effect_boot_validate <- function(B, level) {
  if (!is.numeric(B) || length(B) != 1L || !is.finite(B) || B != floor(B) || B < 2 || B > .Machine$integer.max)
    .agri_stop("`B` must be a finite integer of at least two replicates.")
  if (!is.numeric(level) || length(level) != 1L || !is.finite(level) || level <= 0 || level >= 1)
    .agri_stop("`level` must be strictly between zero and one.")
  if (B < 999L) .agri_warn("Small bootstrap budget: use at least 999 replicates and check Monte Carlo stability for publication.")
  invisible(TRUE)
}

.effect_boot_draws <- function(plan, statistic, B, seed, level) {
  .effect_boot_validate(B, level)
  point <- statistic(plan$groups)
  if (!length(point) || any(!is.finite(point))) .agri_stop("Requested effect is not estimable.")
  res <- .agri_boot_run(B,seed,FALSE,function(i)
    .agri_boot_attempt(function() statistic(plan$draw())))
  collected <- .agri_boot_collect(res, length(point), min_valid = .8)
  valid <- collected$valid
  draws <- collected$draws[, valid, drop = FALSE]
  intervals <- .agri_boot_ci(point, draws, level, "percentile")
  list(point = point, draws = draws, lower = intervals$lower, upper = intervals$upper, B_valid = sum(valid),
       diagnostics = collected$ledger, bootstrap_summary = collected$summary)
}

.effect_shift_vector <- function(groups) {
  vapply(seq_along(groups), function(i) if (i == 1L) 0 else
    unname(.pair_effect(groups[[i]], groups[[1L]])["hodges_lehmann"]), numeric(1))
}

#' Effect estimates
#'
#' @description
#' Estimates of the effect declared in `agri_rank(estimand = )`. The descriptive
#' block (`cell`, `n`, `median`, `mean_rank`) is always reported, and the
#' estimator of the declared estimand is added beside it:
#'
#' * `"relative_effect"`: the empirical observation-weighted pooled relative
#'   effect, `p_i = (Rbar_i - 0.5) / N`, including half credit for ties.
#'   `relative_effect_unweighted` uses equal weights for represented cells.
#'   This descriptive effect need not equal an engine's unweighted relative
#'   effect or the estimand of its omnibus test.
#' * `"location_shift"`: the Hodges-Lehmann shift of each cell against the first
#'   level, with the reference level named in its own column. Location shift is a
#'   comparison to the first level; this generic estimate uses all cross-cell differences.
#' * `"distribution"`: the descriptive block alone, because the target is the
#'   whole distribution and not a single summary number.
#'
#' Before 0.14.1 the declaration changed nothing at all: the same table came back
#' for the three values, so a user who declared a relative-effect analysis
#' received medians without being told. See finding 2 of RELATORIO-AO-AUTOR.md.
#' When the selected engine estimates effects itself (nparLD and the native wild
#' bootstrap do), those engine estimates are returned, and `fit$estimand_source`
#' records that the declared estimand was answered by the engine rather than by
#' this function.
#'
#' @param x agri_rank_fit.
#' @param ci Request pointwise percentile bootstrap intervals for supported
#'   independent-cell or complete-block designs; unsupported structures fail explicitly.
#' @param level Confidence level for interval estimates.
#' @param B Resampling replicates for interval estimates.
#' @param seed Seed for interval estimates.
#' @return A data frame with one row per treatment cell.
#' @export
agri_effects <- function(x, ci = FALSE, level = 0.95, B = if (ci) 999 else 0, seed = 1) {
  if (!inherits(x, "agri_rank_fit")) .agri_stop("`x` must be an agri_rank_fit.")
  est <- x$estimand %||% "relative_effect"
  if (!is.null(x$engine$effects) && identical(est, "relative_effect")) {
    ans <- x$engine$effects
    attr(ans, "estimand_scope") <- "backend-specific relative effect; see engine documentation"
    if (isTRUE(ci)) .agri_stop("Effect confidence intervals are not standardized for this backend; use a supported native contrast.")
    return(ans)
  }
  if (!is.null(x$engine$effects) && identical(est, "location_shift"))
    .agri_stop("A location shift is not supplied by this repeated relative-effect engine.")
  dat <- x$design$data; y <- x$response; trt <- x$design$predictors
  if (!length(trt)) return(data.frame())
  cell <- .interaction_key(dat, trt)
  lev <- levels(cell)
  yy <- dat[[y]]
  yy[!is.finite(yy) | is.na(cell)] <- NA_real_
  rr <- rank(yy, na.last = "keep", ties.method = "average")
  n_obs <- sum(!is.na(yy))
  out <- lapply(lev, function(g) {
    sel <- !is.na(yy) & !is.na(cell) & cell == g
    z <- yy[sel]
    ni <- length(z)
    mr <- if (ni) mean(rr[sel]) else NA_real_
    data.frame(cell = g, n = ni, median = stats::median(z), mean_rank = mr,
               stringsAsFactors = FALSE)
  })
  if (!length(out)) return(data.frame())
  eff <- do.call(rbind, out)
  groups <- lapply(lev, function(g) yy[!is.na(yy) & cell == g])
  if (identical(est, "relative_effect")) {
    # N is the number of analyzed observations, so a cell effect is always on the
    # same scale as the pooled sample it is compared with.
    eff$relative_effect <- if (n_obs) (eff$mean_rank - 0.5) / n_obs else rep(NA_real_, nrow(eff))
    eff$relative_effect_unweighted <- .rank_mixture_effects(groups)$unweighted
    attr(eff, "estimand_scope") <- "descriptive observed-cell mixtures; weighted and equal-cell weighted; not necessarily omnibus estimand"
  } else if (identical(est, "location_shift")) {
    ref <- lev[1L]
    xr <- yy[!is.na(yy) & cell == ref]
    eff$reference <- ref
    eff$hodges_lehmann <- vapply(lev, function(g) {
      if (identical(as.character(g), as.character(ref))) return(if (length(xr)) 0 else NA_real_)
      .pair_effect(yy[!is.na(yy) & cell == g], xr)[["hodges_lehmann"]]
    }, numeric(1))
  }
  if (isTRUE(ci)) {
    if (!est %in% c("relative_effect", "location_shift"))
      .agri_stop("No scalar effect interval is defined for this estimand.")
    plan <- .effect_boot_plan(x, cell)
    k <- nrow(eff)
    stat <- if (est == "relative_effect") function(g) {
      z <- .rank_mixture_effects(g); c(z$weighted, z$unweighted)
    } else {
      if (any(as.double(lengths(plan$groups))*length(plan$groups[[1L]]) > 1e6))
        .agri_stop("Exact HL bootstrap exceeds the current pair-difference limit; approximate HL intervals are not implemented.")
      .effect_shift_vector
    }
    b <- .effect_boot_draws(plan, stat, B, seed, level)
    i <- seq_len(k)
    eff$lower <- b$lower[i]; eff$upper <- b$upper[i]
    if (est == "relative_effect") {
      eff$lower_unweighted <- b$lower[k+i]; eff$upper_unweighted <- b$upper[k+i]
    }
    eff$ci_method <- paste(plan$method, "pointwise percentile")
    eff$ci_level <- level; eff$B_requested <- B; eff$B_valid <- b$B_valid
    attr(eff, "diagnostics") <- b$diagnostics
    attr(eff, "bootstrap_summary") <- b$bootstrap_summary
    eff$bootstrap_scope <- if (length(x$design$block)) "population of independent blocks" else "observed complete responses within independent cells"
  }
  eff
}

# A specified factor is compared conditionally on ALL other treatment factors.
# No silent marginalization over a factor, or first-row selection in a stratum.
.pairwise_spec <- function(predictors, by, factor) {
  by <- by %||% character()
  if (!is.character(by) || anyNA(by) || anyDuplicated(by) || any(!by %in% predictors))
    .agri_stop("Unknown variable or invalid conditioning factor in `by`.")
  if (!is.null(factor)) {
    if (!is.character(factor) || length(factor) != 1L || is.na(factor) || !factor %in% predictors)
      .agri_stop("Unknown variable requested as contrast factor.")
    if (factor %in% by) .agri_stop("Contrast factor cannot also be a conditioning factor.")
    by <- unique(c(by, setdiff(predictors, factor)))
  }
  compare <- setdiff(predictors, by)
  if (!length(compare)) .agri_stop("No treatment factor remains after conditioning.")
  list(by = by, compare = compare)
}

.pairwise_generic_guard <- function(x) {
  d <- x$design
  if (!d$design %in% c("crd", "rcbd", "factorial") || length(d$subject) || length(d$environment) ||
      length(d$block) > 1L || length(intersect(d$quantitative, d$predictors)))
    .agri_stop("Generic pairwise comparisons do not support this dependence structure or quantitative factors; use a design-aware contrast engine.")
}

.make_pairwise_C <- function(engine, by = NULL, factor = NULL) {
  grid <- engine$prep$cell_grid
  p <- engine$p_vector
  if (is.null(factor)) factor <- tail(engine$prep$within, 1L)
  spec <- .pairwise_spec(names(grid), by, factor)
  strata_vars <- spec$by
  if (!length(strata_vars)) strata <- factor(rep("all", nrow(grid))) else strata <- .interaction_key(grid, strata_vars)
  rows <- list(); labs <- character(); metadata <- list(); z <- 1L
  for (s in levels(strata)) {
    idx <- which(strata == s)
    vals <- unique(as.character(grid[[factor]][idx]))
    if (length(vals) < 2L) next
    cmb <- combn(vals, 2L, simplify = FALSE)
    for (cc in cmb) {
      i1 <- idx[as.character(grid[[factor]][idx]) == cc[1L]]
      i2 <- idx[as.character(grid[[factor]][idx]) == cc[2L]]
      if (length(i1) != 1L || length(i2) != 1L) .agri_stop("Repeated contrast cell is ambiguous.")
      metadata[[z]] <- data.frame(stratum=s, group1=cc[1L], group2=cc[2L], stringsAsFactors=FALSE)
      r <- numeric(length(p)); r[i1] <- 1; r[i2] <- -1
      rows[[z]] <- r; labs[z] <- paste0(if (s == "all") "" else paste0(s, ": "), cc[1L], " - ", cc[2L]); z <- z + 1L
    }
  }
  if (!length(rows)) .agri_stop("No estimable pairwise contrast family.")
  C <- do.call(rbind, rows); rownames(C) <- labs
  attr(C, "pair_metadata") <- do.call(rbind, metadata)
  C
}

#' Pairwise comparisons
#' @param x agri_rank_fit.
#' @param by Conditioning factor(s). For ordinary independent/block designs,
#'   comparisons are formed within levels of `by`; for native repeated wild fits,
#'   `by` defines repeated-measures strata.
#' @param factor Factor to compare for native repeated wild fits.
#' @param adjust Multiplicity method for ordinary comparisons.
#' @export
agri_pairs <- function(x, by = NULL, factor = NULL, method = c("wilcoxon", "conover"), adjust = "holm", B = NULL, seed = NULL, level = 0.95, cld = FALSE, alpha = 0.05) {
  if (!inherits(x, "agri_rank_fit")) .agri_stop("`x` must be an agri_rank_fit.")
  method <- if (missing(method) || identical(method,c("wilcoxon","conover"))) "wilcoxon" else match.arg(method, c("wilcoxon", "conover", "artc"))
  if (identical(method, "artc")) {
    out <- .artc_pairs(x, by, factor, adjust, level)
    if (isTRUE(cld)) {
      attr(out,"cld") <- .cld_from_pairs(out,alpha=alpha)
      attr(out,"cld_alpha") <- alpha
    }
    return(out)
  }
  # Letters summarize whichever comparison table this call produces, so the
  # request is simply forwarded to the route that builds it.
  if (identical(method, "conover"))
    return(agri_conover(x, by = by, factor = factor, adjust = adjust,
                        cld = cld, alpha = alpha))
  if (inherits(x$engine, "agri_incomplete_wild")) {
    C <- .make_pairwise_C(x$engine, by = by, factor = factor)
    if (!missing(adjust) && !identical(adjust, "maxT")) .agri_warn("Native repeated comparisons use maxT, not the requested adjustment.")
    out <- .wild_contrast_maxT(x$engine, C, B = B, seed = seed, level = level)
    out <- cbind(out, attr(C, "pair_metadata"))
    if (isTRUE(cld)) {
      attr(out, "cld") <- .cld_from_pairs(out, alpha = alpha)
      attr(out, "cld_alpha") <- alpha
    }
    return(out)
  }
  .pairwise_generic_guard(x)
  if (tolower(x$method) == "art") {
    .agri_warn("For multifactor ART contrasts, ARTool's ART-C procedure is preferred. The generic comparisons below operate on observed treatment cells and preserve blocks when a complete paired block comparison is available.")
  }
  dat <- x$design$data; y <- x$response
  spec <- .pairwise_spec(x$design$predictors, by, factor)
  by <- spec$by; compare_vars <- spec$compare
  if (length(compare_vars) != 1L && is.null(by)) {
    # Treat factorial combinations as treatment cells. The user can request
    # scientifically clearer simple effects with `by=`.
    cell <- .interaction_key(dat, x$design$predictors)
    dat$.agri_cell <- cell; compare_var <- ".agri_cell"
  } else if (length(compare_vars) == 1L) compare_var <- compare_vars
  else {
    cell <- .interaction_key(dat, compare_vars)
    dat$.agri_cell <- cell; compare_var <- ".agri_cell"
  }
  strata <- if (is.null(by) || !length(by)) factor(rep("all", nrow(dat))) else .interaction_key(dat, by)
  ans <- list(); z <- 1L
  for (st in levels(strata)) {
    ds <- dat[strata == st, , drop = FALSE]
    grp <- droplevels(.safe_factor(ds[[compare_var]]))
    vals <- levels(grp)
    if (length(vals) < 2L) next
    cmb <- combn(vals, 2L, simplify = FALSE)
    for (cc in cmb) {
      d1 <- ds[grp == cc[1L], , drop = FALSE]; d2 <- ds[grp == cc[2L], , drop = FALSE]
      paired <- length(x$design$block) == 1L; wt <- NULL
      ef <- c(A=NA_real_, cliff_delta=NA_real_, hodges_lehmann=NA_real_)
      n_pairs <- NA_integer_; status <- "ok"; median_difference <- NA_real_
      if (length(x$design$block) == 1L) {
        b <- x$design$block[1L]
        # Pair only when each block contributes at most one observation to each compared cell.
        if (!anyDuplicated(d1[[b]]) && !anyDuplicated(d2[[b]])) {
          m <- merge(d1[c(b, y)], d2[c(b, y)], by = b, suffixes = c(".1", ".2"))
          m <- m[is.finite(m[[paste0(y,".1")]]) & is.finite(m[[paste0(y,".2")]]), , drop = FALSE]
          n_pairs <- nrow(m)
          if (nrow(m) >= 2L && nrow(m) == length(unique(ds[[b]]))) {
            wt <- tryCatch(stats::wilcox.test(m[[paste0(y,".1")]], m[[paste0(y,".2")]], paired = TRUE, exact = FALSE, conf.int = FALSE), error = function(e) NULL)
            dif <- m[[paste0(y,".1")]] - m[[paste0(y,".2")]]
            # Paired versions of the two effect-size measures, computed on the
            # within-block differences. Leaving them absent made the blocked
            # design, the most common one in agronomic experimentation, the only
            # one without effect sizes in the table.
            ef["A"] <- mean(dif > 0) + 0.5 * mean(dif == 0)
            ef["cliff_delta"] <- 2 * ef["A"] - 1
            median_difference <- stats::median(dif)
            # Paired Hodges-Lehmann is the median of Walsh averages, not median(dif).
            if (length(dif) <= 1000L) {
              walsh <- outer(dif, dif, "+")/2
              ef["hodges_lehmann"] <- stats::median(walsh[upper.tri(walsh, diag=TRUE)])
            } else status <- "paired HL unavailable above 1000 pairs"
          }
        }
      }
      if (paired && is.null(wt) && identical(status,"ok")) status <- "incomplete, replicated or non-estimable paired comparison"
      if (!paired) {
        x1 <- d1[[y]][is.finite(d1[[y]])]; x2 <- d2[[y]][is.finite(d2[[y]])]
        wt <- tryCatch(stats::wilcox.test(x1, x2, exact = FALSE), error = function(e) NULL)
        ef <- .pair_effect(x1, x2)
      }
      ans[[z]] <- data.frame(
        stratum = st, group1 = cc[1L], group2 = cc[2L], paired_by_block = paired,
        A = unname(ef["A"]), cliff_delta = unname(ef["cliff_delta"]),
        hodges_lehmann = unname(ef["hodges_lehmann"]),
        median_paired_difference = median_difference, n_pairs = n_pairs,
        effect_definition = if (paired) "within-block superiority; scaled sign effect; Walsh pseudomedian" else "cross-cell superiority; Cliff delta; HL shift",
        p_value = if (is.null(wt) || !is.finite(wt$p.value)) NA_real_ else wt$p.value,
        status = if (!is.null(wt) && !is.finite(wt$p.value)) "undefined test statistic" else if (is.null(wt) && status == "ok") "non-estimable" else status,
        stringsAsFactors = FALSE
      )
      z <- z + 1L
    }
  }
  if (!length(ans)) return(data.frame())
  ans <- do.call(rbind, ans); ans$p_adjusted <- .inference_adjust(ans$p_value, adjust)
  ans$adjustment <- adjust; ans$adjustment_scope <- "all requested strata"
  if (any(!is.finite(ans$p_value))) .agri_warn("Some comparisons are not estimable; no independent fallback was used for blocked data.")
  if (isTRUE(cld)) {
    attr(ans, "cld") <- .cld_from_pairs(ans, alpha = alpha)
    attr(ans, "cld_alpha") <- alpha
  }
  ans
}


.pmcmr_matrix_long <- function(z, stratum = "all", blocked = FALSE) {
  pmat <- z$p.value
  if (is.null(pmat)) .agri_stop("PMCMRplus result did not expose a p-value matrix.")
  smat <- z$statistic %||% matrix(NA_real_, nrow(pmat), ncol(pmat), dimnames = dimnames(pmat))
  rows <- list(); k <- 1L
  for (i in seq_len(nrow(pmat))) {
    for (j in seq_len(ncol(pmat))) {
      pv <- pmat[i, j]
      if (!is.na(pv)) {
        rows[[k]] <- data.frame(
          stratum = stratum,
          group1 = rownames(pmat)[i], group2 = colnames(pmat)[j],
          paired_by_block = blocked,
          statistic = if (all(dim(smat) == dim(pmat))) smat[i, j] else NA_real_,
          p_value = NA_real_, p_adjusted = as.numeric(pv),
          stringsAsFactors = FALSE
        )
        k <- k + 1L
      }
    }
  }
  if (!length(rows)) return(data.frame())
  do.call(rbind, rows)
}

#' Conover all-pairs comparisons
#'
#' @description
#' Performs Conover all-pairs rank comparisons using the official PMCMRplus
#' implementations. For one-way/CRD data, the Kruskal-type Conover procedure is
#' used. For a complete unreplicated RCBD, the Friedman-type Conover procedure
#' is used so block pairing is preserved. Factorial simple effects can be
#' requested through `by`.
#' @param x agri_rank_fit.
#' @param by Optional conditioning factor(s) for simple effects.
#' @param factor Optional factor to compare. If omitted, the non-conditioning
#'   treatment factor is used; factorial cells are compared when necessary.
#' @param adjust PMCMRplus p-value adjustment method.
#' @export
agri_conover <- function(x, by = NULL, factor = NULL, adjust = "holm", cld = FALSE,
                         alpha = 0.05) {
  if (!inherits(x, "agri_rank_fit")) .agri_stop("`x` must be an agri_rank_fit.")
  .require_pkg("PMCMRplus", "Conover multiple comparisons")
  if (inherits(x$engine, "agri_incomplete_wild")) .agri_stop("Conover comparisons are not defined for the native incomplete repeated-measures engine.")
  .pairwise_generic_guard(x)
  dat <- x$design$data; y <- x$response
  spec <- .pairwise_spec(x$design$predictors, by, factor)
  by <- spec$by; compare_vars <- spec$compare
  # Name the offending variable instead of failing inside a data-frame subscript.
  bad <- setdiff(c(compare_vars, by), names(dat))
  if (length(bad))
    .agri_stop("Unknown variable(s) requested for Conover comparisons: ", paste(bad, collapse = ", "))
  if (length(compare_vars) > 1L) {
    dat$.agri_cell <- .interaction_key(dat, compare_vars)
    compare_var <- ".agri_cell"
  } else compare_var <- compare_vars[1L]
  strata <- if (!length(by)) factor(rep("all", nrow(dat))) else .interaction_key(dat, by)
  ans <- list(); z <- 1L
  for (st in levels(strata)) {
    ds <- dat[strata == st, , drop = FALSE]
    expected_groups <- unique(as.character(ds[[compare_var]]))
    expected_blocks <- if (length(x$design$block)) unique(as.character(ds[[x$design$block]])) else character()
    keep <- stats::complete.cases(ds[, unique(c(y, compare_var, x$design$block)), drop = FALSE]) & is.finite(ds[[y]])
    ds <- ds[keep, , drop = FALSE]
    grp <- droplevels(.safe_factor(ds[[compare_var]]))
    if (!setequal(levels(grp), expected_groups)) .agri_stop("Conover cannot report a complete family with a group entirely missing.")
    if (length(expected_blocks) && !setequal(as.character(ds[[x$design$block]]), expected_blocks))
      .agri_stop("Friedman-type Conover cannot silently omit complete missing blocks.")
    if (nlevels(grp) < 2L) next
    if (!length(x$design$block)) {
      raw <- PMCMRplus::kwAllPairsConoverTest(x = ds[[y]], g = grp, p.adjust.method = "none")
      adj <- if (identical(adjust, "none")) raw else PMCMRplus::kwAllPairsConoverTest(x = ds[[y]], g = grp, p.adjust.method = adjust)
      tab <- .pmcmr_matrix_long(adj, stratum = st, blocked = FALSE)
      rawtab <- .pmcmr_matrix_long(raw, stratum = st, blocked = FALSE)
      key <- paste(rawtab$group1, rawtab$group2, sep = "\r")
      tab$p_value <- rawtab$p_adjusted[match(paste(tab$group1, tab$group2, sep = "\r"), key)]
      tab$method <- "Conover all-pairs after Kruskal-type ranking"
    } else if (length(x$design$block) == 1L) {
      b <- x$design$block[1L]
      tb <- table(ds[[b]], grp)
      if (!length(tb) || any(tb != 1L)) {
        .agri_stop("Friedman-type Conover requires a complete unreplicated block layout within each requested stratum. Use another design-aware contrast method for incomplete or replicated block cells.")
      }
      bl <- droplevels(.safe_factor(ds[[b]]))
      raw <- PMCMRplus::frdAllPairsConoverTest(y = ds[[y]], groups = grp, blocks = bl, p.adjust.method = "none")
      adj <- if (identical(adjust, "none")) raw else PMCMRplus::frdAllPairsConoverTest(y = ds[[y]], groups = grp, blocks = bl, p.adjust.method = adjust)
      tab <- .pmcmr_matrix_long(adj, stratum = st, blocked = TRUE)
      rawtab <- .pmcmr_matrix_long(raw, stratum = st, blocked = TRUE)
      if (!nrow(tab)) {
        # Perfectly concordant blocks leave the Friedman-type Conover statistic
        # undefined, because the within-block residual variation is zero.
        .agri_warn(sprintf("Stratum '%s': the Friedman-type Conover statistic is undefined because the block rankings agree perfectly. No pairwise comparison is reported for this stratum.", st))
        next
      }
      key <- paste(rawtab$group1, rawtab$group2, sep = "\r")
      tab$p_value <- rawtab$p_adjusted[match(paste(tab$group1, tab$group2, sep = "\r"), key)]
      tab$method <- "Conover all-pairs after Friedman-type ranking"
    } else .agri_stop("Conover adapter currently supports zero or one declared block factor.")
    if (nrow(tab)) { ans[[z]] <- tab; z <- z + 1L }
  }
  if (!length(ans)) return(data.frame())
  out <- do.call(rbind, ans); rownames(out) <- NULL
  attr(out, "adjust") <- adjust
  out$adjustment <- adjust; out$adjustment_scope <- "within stratum"
  if (isTRUE(cld)) {
    # Letters summarize the same adjusted p-values, computed within each
    # stratum. They are an aid to reading the table, not a replacement for it.
    attr(out, "cld") <- .cld_from_pairs(out, alpha = alpha)
    attr(out, "cld_alpha") <- alpha
  }
  out
}

# Finite nonzero contrast rows with sum zero. Named columns are reordered only
# after exact matching; positional columns follow the documented cell order.
.validate_effect_C <- function(C, cells, labels = NULL) {
  C <- as.matrix(C)
  if (!is.numeric(C) || !nrow(C) || ncol(C) != length(cells) || any(!is.finite(C)))
    .agri_stop("Contrast matrix must have finite numeric columns matching the cell grid.")
  if (!is.null(colnames(C))) {
    if (anyDuplicated(colnames(C)) || !setequal(colnames(C), cells))
      .agri_stop("Named contrast columns must match cell labels exactly.")
    C <- C[,cells,drop=FALSE]
  }
  scale <- rowSums(abs(C))
  if (any(scale == 0 | abs(rowSums(C)) > 1e-10*scale)) .agri_stop("Contrast rows must be nonzero and sum to zero.")
  if (!is.null(labels)) {
    if (length(labels) != nrow(C) || anyNA(labels) || anyDuplicated(labels)) .agri_stop("Contrast labels must be unique and match rows.")
    rownames(C) <- as.character(labels)
  }
  if (is.null(rownames(C))) rownames(C) <- paste0("C",seq_len(nrow(C)))
  if (anyNA(rownames(C)) || anyDuplicated(rownames(C))) .agri_stop("Contrast labels must be unique.")
  C
}

#' User-defined contrasts
#' @export
agri_contrast <- function(x, C, labels = NULL, B = NULL, seed = NULL, adjust = "holm", level = 0.95) {
  if (!inherits(x, "agri_rank_fit")) .agri_stop("`x` must be an agri_rank_fit.")
  if (inherits(x$engine, "agri_incomplete_wild")) {
    grid <- x$engine$prep$cell_grid
    C <- .validate_effect_C(C, as.character(.interaction_key(grid,names(grid))), labels)
    if (!missing(adjust) && !identical(adjust,"maxT")) .agri_warn("Native repeated contrasts use maxT, not the requested adjustment.")
    return(.wild_contrast_maxT(x$engine, C, B = B, seed = seed, level = level))
  }
  if (!identical(x$estimand, "relative_effect")) .agri_stop("Generic contrast inference currently requires the relative_effect estimand.")
  cell <- .interaction_key(x$design$data, x$design$predictors)
  C <- .validate_effect_C(C, levels(cell), labels)
  plan <- .effect_boot_plan(x,cell)
  B <- B %||% 1999L; seed <- seed %||% x$seed
  stat <- function(g) as.numeric(C %*% .rank_mixture_effects(g)$weighted)
  b <- .effect_boot_draws(plan,stat,B,seed,level)
  se <- apply(b$draws,1L,stats::sd)
  z <- ifelse(is.finite(se) & se > 0, b$point/se, NA_real_)
  pv <- 2*stats::pnorm(-abs(z))
  out <- data.frame(contrast=rownames(C),estimate=b$point,SE=se,statistic=z,
    p_value=pv,p_adjusted=.inference_adjust(pv,adjust),lower=b$lower,upper=b$upper,
    estimand="weighted pooled relative-effect contrast", test="exploratory Wald using bootstrap SE",
    ci_method=paste(plan$method,"pointwise percentile"),ci_level=level,
    adjustment=adjust,adjustment_scope="all requested contrast rows",B_requested=B,B_valid=b$B_valid,
    bootstrap_scope=if (length(x$design$block)) "population of independent blocks" else "observed complete responses within independent cells",
    status=ifelse(is.finite(z),"ok","zero or undefined bootstrap SE"),stringsAsFactors=FALSE)
  attr(out,"contrast_matrix") <- C
  attr(out,"diagnostics") <- b$diagnostics
  attr(out,"bootstrap_summary") <- b$bootstrap_summary
  out
}

# Letters are only interpretable within a stratum: two treatments compared in
# different simple-effect strata were never tested against each other, so a
# single global display would invite a comparison the data do not support.
.cld_from_pairs <- function(pr, alpha = 0.05) {
  .inference_probability(alpha,"alpha")
  .require_pkg("multcompView", "compact letter displays")
  pr <- as.data.frame(pr)
  if ("comparison_factor" %in% names(pr) && length(unique(pr$comparison_factor))>1L)
    .agri_stop("Subset to one comparison direction before creating letters; multidirectional alphabets are not yet implemented.")

  # Contrast tables from the native wild-rank engine label each comparison as
  # "stratum: g1 - g2" instead of carrying group columns. Recover the groups so
  # that the same letter display serves every engine.
  if (!all(c("group1", "group2") %in% names(pr)) && "contrast" %in% names(pr)) {
    lab <- as.character(pr$contrast)
    has_st <- grepl(":", lab, fixed = TRUE)
    st <- ifelse(has_st, trimws(sub(":.*$", "", lab)), "all")
    rest <- ifelse(has_st, trimws(sub("^[^:]*:", "", lab)), lab)
    parts <- strsplit(rest, "\\s+-\\s+")
    if (any(lengths(parts) != 2L))
      .agri_stop("CLD requires all-pairs comparisons. This table holds contrasts that are not simple pairwise differences, so a letter display would misrepresent them.")
    pr$stratum <- st
    pr$group1 <- vapply(parts, `[`, character(1), 1L)
    pr$group2 <- vapply(parts, `[`, character(1), 2L)
  }
  if (!all(c("group1", "group2") %in% names(pr)))
    .agri_stop("CLD currently requires ordinary pairwise group comparisons.")

  # A letter display is only interpretable when every pair of the compared
  # groups was actually tested. A user-defined subset of contrasts would give
  # letters that suggest comparisons the analysis never made.
  strata0 <- if ("stratum" %in% names(pr)) as.character(pr$stratum) else rep("all", nrow(pr))
  if (!nrow(pr) || anyNA(strata0) || any(!nzchar(strata0))) .agri_stop("Missing comparison strata.")
  for (st in unique(strata0)) {
    s <- pr[strata0 == st, , drop = FALSE]
    g <- unique(c(s$group1, s$group2))
    if (nrow(s) != choose(length(g), 2L))
      .agri_stop(sprintf("Stratum '%s' has %d comparison(s) among %d groups, but a letter display needs all %d pairs. Use the comparison table directly.",
                         st, nrow(s), length(g), choose(length(g), 2L)))
  }

  strata <- strata0
  out <- lapply(unique(strata), function(st) {
    s <- pr[strata == st, , drop = FALSE]
    # Multiplicity-adjusted p-values first: the max-T column of the native
    # engine is already simultaneous over the pairwise family.
    pv <- s$p_adjusted %||% s$p_adjusted_maxT %||% s$p_value
    if (any(!is.finite(pv) | pv < 0 | pv > 1))
      .agri_stop(sprintf("Stratum '%s' has undefined or invalid p-values; no finite adjusted p-value family is available for a complete letter display.", st))
    g <- unique(as.character(c(s$group1, s$group2)))
    g1 <- match(as.character(s$group1), g); g2 <- match(as.character(s$group2), g)
    if (anyNA(g) || anyNA(g1) || anyNA(g2) || any(g1 == g2) ||
        anyDuplicated(paste(pmin(g1, g2), pmax(g1, g2), sep = ":")))
      .agri_stop(sprintf("Stratum '%s' has duplicate, missing, or self comparisons.", st))
    pm <- matrix(1, length(g), length(g), dimnames = list(g, g))
    pm[cbind(g1, g2)] <- pv
    pm[cbind(g2, g1)] <- pv
    lt <- .cld_verified_membership(pm < alpha)$legacy
    data.frame(stratum = st, group = names(lt), letter = unname(lt),
               stringsAsFactors = FALSE)
  })
  out <- do.call(rbind, out[!vapply(out, is.null, logical(1))])
  if (is.null(out)) .agri_stop("No finite adjusted p-value is available for a letter display.")
  if (all(out$stratum == "all")) out$stratum <- NULL
  rownames(out) <- NULL
  attr(out, "alpha") <- alpha
  out
}

#' Compact letter display
#'
#' The comparison route is part of the contract: `method` decides whether the
#' letters come from the paired signed-rank route or from Conover all-pairs
#' comparisons, and the two can give different letters on the same fit. It is
#' therefore an explicit argument rather than a value forwarded through `...`.
#' @param x An `agri_rank_fit`, or a comparison table already produced by
#'   `agri_pairs()` or `agri_conover()`.
#' @param method Comparison route, with the same vocabulary as `agri_pairs()`.
#' @param adjust Multiplicity adjustment.
#' @param alpha Significance level that defines the letters.
#' @export
agri_cld <- function(x, method = c("wilcoxon", "conover"), adjust = "holm", alpha = 0.05, ...) {
  method <- if (missing(method) || identical(method,c("wilcoxon","conover"))) "wilcoxon" else match.arg(method,c("wilcoxon","conover","artc"))
  # Accept either a fitted model, in which case the pairwise table is computed
  # here, or a table already produced by agri_pairs() or agri_conover().
  pr <- if (is.data.frame(x)) x else agri_pairs(x, method = method, adjust = adjust, ...)
  .cld_from_pairs(pr, alpha = alpha)
}
