# Internal resampling contracts. A plan describes a sampling mechanism, not
# a guarantee of valid inference. Engines must establish exchangeability.
.agri_boot_plan <- function(data, method = c("cases", "stratified", "cluster", "hierarchical", "wild"),
                            strata = NULL, cluster = NULL, unit = NULL,
                            multiplier = c("rademacher", "webb")) {
  method <- match.arg(method)
  multiplier <- match.arg(multiplier)
  if (!is.data.frame(data) || !nrow(data)) .agri_stop("Bootstrap requires a nonempty data frame.")
  n <- nrow(data)
  ids <- function(x, label) {
    if (is.null(x)) return(NULL)
    if (!is.character(x) || length(x) != 1L || anyNA(x) || !x %in% names(data))
      .agri_stop("Bootstrap ", label, " must name one existing variable.")
    v <- data[[x]]
    if (!is.atomic(v) || !is.null(dim(v)) || anyNA(v) || any(!nzchar(as.character(v))) ||
        (is.numeric(v) && any(!is.finite(v))))
      .agri_stop("Invalid bootstrap ", label, " identifiers.")
    as.character(v)
  }
  st <- ids(strata, "strata"); cl <- ids(cluster, "cluster"); un <- ids(unit, "unit")
  if (method == "cases" && any(!vapply(list(st, cl, un), is.null, logical(1))))
    .agri_stop("Cases bootstrap cannot discard supplied dependence or strata identifiers.")
  if (method == "stratified" && (is.null(st) || !is.null(cl) || !is.null(un)))
    .agri_stop("Stratified cases require strata only.")
  if (method %in% c("cluster", "hierarchical") && is.null(cl))
    .agri_stop("Cluster or hierarchical bootstrap requires a cluster identifier.")
  if (method == "hierarchical" && (is.null(un) || identical(cluster, unit)))
    .agri_stop("Hierarchical bootstrap requires a distinct nested unit identifier.")
  if (method != "hierarchical" && !is.null(un)) .agri_stop("Nested units require a hierarchical plan.")
  if (method == "wild" && !is.null(st)) .agri_stop("Stratified wild plans are not implemented.")
  # Preserve first-occurrence order; avoid concatenated identifier collisions.
  row_groups <- if (is.null(cl)) as.list(seq_len(n)) else
    unname(split(seq_len(n), match(cl, unique(cl))))
  group_strata <- if (is.null(st)) rep("all", length(row_groups)) else
    vapply(row_groups, function(i) {
      v <- unique(st[i]); if (length(v) != 1L) .agri_stop("A cluster crosses bootstrap strata.")
      v
    }, character(1))
  batches <- unname(split(seq_along(row_groups), match(group_strata, unique(group_strata))))
  if (any(lengths(batches) < 2L)) .agri_stop("Bootstrap requires at least two independent units per sampling stratum.")
  nested <- if (method == "hierarchical") lapply(row_groups, function(i) {
    g <- un[i]; unname(split(i, match(g, unique(g))))
  }) else NULL
  if (!is.null(nested) && any(lengths(nested) < 2L))
    .agri_stop("Hierarchical bootstrap requires at least two nested units per cluster.")
  structure(list(method = method, n = n, strata = strata, cluster = cluster,
                 unit = unit, groups = row_groups, batches = batches, nested = nested,
                 multiplier = multiplier, n_units = length(row_groups),
                 units_per_stratum = lengths(batches),
                 inference = "sampling mechanism only; engine-specific validation required"),
            class = "agri_boot_plan_internal")
}

# Draw one replicate. Keep both original row indices and draw-instance IDs.
# Multipliers and case frequencies are distinct objects and must not be confused
# with the observation weights supplied to a regression engine.
.agri_boot_draw <- function(plan) {
  if (!inherits(plan, "agri_boot_plan_internal")) .agri_stop("Invalid bootstrap plan.")
  if (plan$method == "wild") {
    support <- if (plan$multiplier == "webb") c(-sqrt(1.5), -1, -sqrt(.5), sqrt(.5), 1, sqrt(1.5)) else c(-1, 1)
    w <- support[sample.int(length(support), plan$n_units, replace = TRUE)]
    ans <- numeric(plan$n)
    for (j in seq_along(plan$groups)) ans[plan$groups[[j]]] <- w[j]
    return(list(multipliers = ans, unit_multipliers = w))
  }
  g <- unlist(lapply(plan$batches, function(i) i[sample.int(length(i), length(i), replace = TRUE)]), use.names = FALSE)
  pieces <- lapply(g, function(j) {
    if (is.null(plan$nested)) return(list(indices = plan$groups[[j]], unit_instance = rep(1L, length(plan$groups[[j]]))))
    ng <- plan$nested[[j]]
    h <- sample.int(length(ng), length(ng), replace = TRUE)
    list(indices = unlist(ng[h], use.names = FALSE), unit_instance = rep(seq_along(h), lengths(ng[h])))
  })
  ii <- unlist(lapply(pieces, `[[`, "indices"), use.names = FALSE)
  list(indices = ii, frequencies = tabulate(ii, nbins = plan$n),
       cluster_instance = rep(seq_along(g), lengths(lapply(pieces, `[[`, "indices"))),
       unit_instance = unlist(lapply(pieces, `[[`, "unit_instance"), use.names = FALSE),
       drawn_units = g)
}

.agri_boot_observation_weights <- function(weights, indices, n) {
  if (is.null(weights)) return(NULL)
  if (!is.numeric(weights) || length(weights) != n || any(!is.finite(weights)))
    .agri_stop("Observation weights are not aligned with original rows.")
  if (!is.numeric(indices) || anyNA(indices) || any(indices != floor(indices) | indices < 1 | indices > n))
    .agri_stop("Invalid bootstrap source indices.")
  weights[indices]
}
