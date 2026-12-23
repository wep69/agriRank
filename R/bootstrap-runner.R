# Each replicate, including model refitting, runs under its own RNG stream.
# A missing seed deliberately consumes the caller's RNG in serial mode only.
.agri_boot_run <- function(B, seed, parallel=FALSE, fun) {
  .agri_boot_validate(B)
  if (!is.logical(parallel) || length(parallel)!=1L || is.na(parallel))
    .agri_stop("parallel must be TRUE or FALSE.")
  if (isTRUE(parallel) && is.null(seed)) .agri_stop("Parallel bootstrap requires an explicit seed.")
  if (!is.null(seed) && (!is.numeric(seed) || length(seed)!=1L || !is.finite(seed) ||
       seed!=floor(seed) || abs(seed)>.Machine$integer.max)) .agri_stop("Invalid integer bootstrap seed.")
  streams <- .agri_substreams(seed,B)
  one <- function(b) .agri_on_stream(if(is.null(streams)) NULL else streams[[b]],fun(b))
  .seed_eval(seed,.agri_lapply(seq_len(B),one,parallel=parallel))
}
