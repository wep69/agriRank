#' @export
agri_tte_bootstrap <- function(data, count, start, end, unit, by=NULL,
                               B=1999L, level=.95, seed=1, parallel=FALSE,
                               min_valid=.8, keep_replicates=FALSE) {
  .agri_boot_validate(B,level,min_valid)
  .sb_check(data,count,c(start,end,unit,by))
  if (length(count)!=1L || length(start)!=1L || length(end)!=1L || length(unit)!=1L || length(by)>1L)
    .agri_stop("Supply one count, start, end and independent unit column; optional group.")
  y <- data[[count]]; lo <- data[[start]]; hi <- data[[end]]
  if (any(y<0 | y!=floor(y)) || !is.numeric(lo) || !is.numeric(hi) ||
      any(!is.finite(lo)) || anyNA(hi) || any(hi<=lo)) .agri_stop("Invalid counts or inspection intervals.")
  visits <- sort(unique(hi[is.finite(hi)]))
  if (!length(visits)) .agri_stop("At least one finite inspection is required.")
  group <- if(is.null(by)) rep("all",nrow(data)) else as.character(data[[by]])
  if(anyNA(group) || any(!nzchar(group))) .agri_stop("Invalid treatment identifiers.")
  keys <- .sb_keys(data,c(by,unit)); u <- keys$id
  pieces <- split(seq_len(nrow(data)),factor(u,levels=seq_len(nrow(keys$grid))))
  g <- vapply(pieces,function(i) group[i[1L]],character(1)); lev <- unique(g)
  # A common complete schedule including zero-count intervals and terminal censoring.
  first <- min(lo)
  counts <- t(vapply(pieces,function(i) {
    j <- i[order(hi[i])]
    if (!identical(as.numeric(hi[j]),c(visits,Inf)) ||
        !identical(as.numeric(lo[j]),c(first,visits)) || sum(y[j])<=0)
      .agri_stop("Each unit needs the common contiguous inspection schedule, including zero counts and terminal Inf censoring.")
    c(cumsum(y[j])[seq_along(visits)],sum(y[j]))
  },numeric(length(visits)+1L)))
  batches <- lapply(lev,function(l) which(g==l))
  if(any(lengths(batches)<2L)) .agri_stop("At least two independent units per group required.")
  stat <- function(ii) unlist(lapply(ii,function(j) {
    z <- colSums(counts[j,,drop=FALSE]); z[seq_along(visits)]/z[length(z)]
  }),use.names=FALSE)
  meta <- data.frame(group=rep(lev,each=length(visits)),time=rep(visits,length(lev)))
  ans <- .sb_run(stat(batches),function() stat(lapply(batches,function(j) j[sample.int(length(j),length(j),TRUE)])),
    meta,"independent units within treatment; observed cumulative event fraction by inspection",B,level,seed,parallel,min_valid,keep_replicates)
  ans$estimand <- "Count-weighted cumulative incidence at observed inspections; final censoring is not proof of permanent nonresponse."
  ans
}
