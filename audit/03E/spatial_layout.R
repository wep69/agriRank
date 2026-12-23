# Descriptive field layout audit (source this file manually; not a package API).
# Coordinates must use a common projected unit within each environment.
audit_spatial_layout <- function(data, environment, x, y) {
  stopifnot(is.data.frame(data), all(c(environment,x,y) %in% names(data)),
            length(unique(c(environment,x,y))) == 3L,
            is.numeric(data[[x]]), is.numeric(data[[y]]),
            !anyNA(data[[environment]]), all(is.finite(data[[x]])), all(is.finite(data[[y]])))
  i <- split(seq_len(nrow(data)), data[[environment]], drop=TRUE)
  do.call(rbind, lapply(names(i), function(e) {
    z <- data[i[[e]], c(x,y), drop=FALSE]
    # Exact nearest-neighbor distances; quadratic memory, explicit size limit.
    if (nrow(z)>2000L) stop("Use a spatial nearest-neighbor index for more than 2000 plots per environment.")
    nearest <- if(nrow(z)>1L) { D <- as.matrix(stats::dist(z)); diag(D)<-Inf; apply(D,1,min) } else NA_real_
    data.frame(environment=e,n_plots=nrow(z),duplicate_coordinates=sum(duplicated(z)),
      median_nearest_distance=if(all(is.na(nearest))) NA_real_ else stats::median(nearest),
      min_nearest_distance=if(all(is.na(nearest))) NA_real_ else min(nearest))
  }))
}
