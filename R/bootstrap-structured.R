# Explicit sampling populations; labels are encoded with integer keys.
.sb_keys <- function(data, vars) {
  if (!is.character(vars) || !length(vars) || anyNA(vars) || anyDuplicated(vars) || !all(vars %in% names(data)))
    .agri_stop("Supply distinct existing column names.")
  codes <- lapply(data[vars], function(v) {
    if (!is.atomic(v) || !is.null(dim(v)) || anyNA(v) || any(!nzchar(as.character(v))) || (is.numeric(v) && any(!is.finite(v))))
      .agri_stop("Invalid grouping identifier.")
    match(v, unique(v))
  })
  k <- do.call(paste, c(codes, sep=":"))
  i <- match(k, unique(k)); list(id=i, grid=data[!duplicated(k),vars,drop=FALSE])
}
.sb_check <- function(data, response, groups) {
  if (!is.data.frame(data) || !nrow(data) || anyDuplicated(names(data))) .agri_stop("A nonempty data frame with unique column names is required.")
  if (!is.character(response) || !length(response) || anyNA(response) || anyDuplicated(response) || !all(response %in% names(data)) ||
      length(intersect(response,groups)) || anyDuplicated(groups)) .agri_stop("Response and grouping columns must be distinct.")
  if (any(!vapply(data[response],function(v) is.numeric(v) && is.null(dim(v)) && all(is.finite(v)),logical(1))))
    .agri_stop("Finite numeric responses are required; missing data need a separate method.")
  invisible(TRUE)
}
.sb_complete <- function(unit, cell) {
  t <- table(unit,cell)
  if (nrow(t)<2L || ncol(t)<2L || any(t!=1L)) .agri_stop("Complete layout with one observation per unit and cell, and at least two units and cells, required.")
}
.sb_rank <- function(y,cell,k) {
  .rank_mixture_effects(unname(split(y,factor(cell,levels=seq_len(k)))) )$unweighted
}
.sb_run <- function(point, draw, meta, scope, B, level, seed, parallel, min_valid, keep_replicates) {
  .agri_boot_validate(B,level,min_valid)
  if (length(point)!=nrow(meta) || any(!is.finite(point))) .agri_stop("Non-estimable original targets.")
  res <- .agri_boot_run(B,seed,parallel,function(b) .agri_boot_attempt(draw))
  z <- .agri_boot_collect(res,length(point),min_valid)
  good <- z$draws[,z$valid,drop=FALSE]
  ci <- .agri_boot_ci(point,good,level,"percentile")
  tab <- cbind(meta,data.frame(estimate=as.numeric(point),SE=ci$se,bias=ci$bias,
    lower=ci$lower,upper=ci$upper,ci_level=level,ci_method="pointwise percentile",B_requested=B,B_valid=sum(z$valid)))
  ans <- list(table=tab,diagnostics=z$ledger,bootstrap_summary=z$summary,sampling_scope=scope,
              inference_status="exploratory; design-specific calibration pending")
  if (isTRUE(keep_replicates)) ans$replicates <- z$draws
  ans
}
#' @export
agri_hierarchy_bootstrap <- function(data, response, block, factors, B=1999L, level=.95, seed=1, parallel=FALSE, min_valid=.8, keep_replicates=FALSE) {
  .sb_check(data,response,c(block,factors))
  if (length(response)!=1L || length(block)!=1L || length(factors)<2L) .agri_stop("One response, one outer block, and at least two treatment factors required.")
  cl <- .sb_keys(data,block); ce <- .sb_keys(data,factors); k <- nrow(ce$grid)
  if (k!=prod(vapply(data[factors],function(v) length(unique(v)),integer(1)))) .agri_stop("Incomplete factorial treatment grid.")
  .sb_complete(cl$id,ce$id)
  # Fixed treatment levels: never independently resample whole-plot treatments.
  plan <- .agri_boot_plan(data,"cluster",cluster=block)
  stat <- function(i) .sb_rank(data[[response]][i],ce$id[i],k)
  meta <- ce$grid; meta$estimand <- "equal-cell relative marginal effect"
  .sb_run(stat(seq_len(nrow(data))),function() stat(.agri_boot_draw(plan)$indices),meta,
          "population of independent complete outer blocks; all nested treatment allocations preserved",
          B,level,seed,parallel,min_valid,keep_replicates)
}

#' @export
agri_repeated_bootstrap <- function(data, response, subject, time, between=NULL, B=1999L, level=.95, seed=1, parallel=FALSE, min_valid=.8, keep_replicates=FALSE) {
  .sb_check(data,response,c(subject,time,between))
  if (length(response)!=1L || length(subject)!=1L || length(time)!=1L) .agri_stop("One response, subject and occasion column required.")
  su <- .sb_keys(data,c(between,subject)); ti <- .sb_keys(data,time)
  if (!length(between)) group <- rep(1L,nrow(data)) else group <- .sb_keys(data,between)$id
  # Require globally unique subject IDs; cannot distinguish reused ID from treatment switching.
  raw <- .sb_keys(data,subject)$id
  if (length(unique(raw))!=nrow(su$grid)) .agri_stop("Subject identifiers must be globally unique across between-subject groups.")
  .sb_complete(su$id,ti$id)
  ce <- .sb_keys(data,c(between,time)); k <- nrow(ce$grid)
  plan <- .agri_boot_plan(data.frame(unit=su$id,group=group),"cluster",strata="group",cluster="unit")
  stat <- function(i) .sb_rank(data[[response]][i],ce$id[i],k)
  meta <- ce$grid; meta$estimand <- "equal-cell relative marginal effect"
  .sb_run(stat(seq_len(nrow(data))),function() stat(.agri_boot_draw(plan)$indices),meta,
          "independent subjects within fixed between-subject groups; complete trajectories",
          B,level,seed,parallel,min_valid,keep_replicates)
}

#' @export
agri_rankings_bootstrap <- function(x, B=1999L, level=.95, seed=1, parallel=FALSE, min_valid=.8, keep_replicates=FALSE) {
  if (!inherits(x,"agri_rankings")) .agri_stop("Supply an agri_rankings object.")
  d <- x$rankings; .sb_check(d,"rank",c("block","item"))
  if (anyDuplicated(d[c("block","item")])) .agri_stop("Duplicate item within block.")
  bl <- .sb_keys(d,"block"); it <- .sb_keys(d,"item"); k <- nrow(it$grid); n <- nrow(bl$grid)
  if (k<2L || n<2L) .agri_stop("At least two items and blocks required.")
  M <- matrix(NA_real_,n,k); M[cbind(bl$id,it$id)] <- d$rank
  pairs <- utils::combn(k,2L); P <- vapply(seq_len(ncol(pairs)),function(j) {
    a <- M[,pairs[1,j]]; b <- M[,pairs[2,j]]
    (a<b)+.5*(a==b)
  },numeric(n)); P <- matrix(P,nrow=n)
  eligible <- colSums(is.finite(P))>=2L
  if (!any(eligible)) .agri_stop("No pair observed in at least two blocks.")
  P <- P[,eligible,drop=FALSE]; pairs <- pairs[,eligible,drop=FALSE]
  meta <- data.frame(item=as.character(it$grid$item[pairs[1,]]),other=as.character(it$grid$item[pairs[2,]]),target="pairwise win share (half ties)",blocks=colSums(is.finite(P)))
  complete <- all(is.finite(M))
  if (complete) meta <- rbind(meta,data.frame(item=as.character(it$grid$item),other=NA_character_,target="mean within-block rank",blocks=n))
  plan <- .agri_boot_plan(data.frame(block=seq_len(n)),"cases")
  stat <- function(i) c(colMeans(P[i,,drop=FALSE],na.rm=TRUE),if(complete) colMeans(M[i,,drop=FALSE]))
  # Retain internally for stability frequencies even when not requested by caller.
  a <- .sb_run(stat(seq_len(n)),function() stat(.agri_boot_draw(plan)$indices),meta,
    "independent sampled ranking blocks; pairwise comparisons conditional on co-occurrence",B,level,seed,parallel,min_valid,TRUE)
  a$omitted_pairs <- sum(!eligible)
  if (complete) {
    rr <- a$replicates[seq.int(ncol(P)+1L,ncol(P)+k),,drop=FALSE]
    rr <- rr[,a$diagnostics$status=="valid",drop=FALSE]
    rankmat <- matrix(apply(rr,2L,rank,ties.method="average"),nrow=k)
    best <- sweep(rr,2L,apply(rr,2L,min),"-")==0
    a$stability <- data.frame(item=as.character(it$grid$item),mean_boot_rank=rowMeans(rankmat),
      first_share=rowMeans(sweep(best,2L,colSums(best),"/")),
      rank_lower=apply(rankmat,1L,stats::quantile,probs=(1-level)/2,names=FALSE),
      rank_upper=apply(rankmat,1L,stats::quantile,probs=(1+level)/2,names=FALSE))
  } else a$stability <- NULL
  if (!isTRUE(keep_replicates)) a$replicates <- NULL
  a
}

#' @export
agri_multienv_bootstrap <- function(data, response, environment, block, factors, scope=c("observed","population"), B=1999L, level=.95, seed=1, parallel=FALSE, min_valid=.8, keep_replicates=FALSE) {
  scope <- match.arg(scope); .sb_check(data,response,c(environment,block,factors))
  if (length(response)!=1L || length(environment)!=1L || length(block)!=1L) .agri_stop("One response, environment and block identifier required.")
  en <- .sb_keys(data,environment); ce <- .sb_keys(data,factors); k <- nrow(ce$grid)
  if (k<2L || k!=prod(vapply(data[factors],function(v) length(unique(v)),integer(1)))) .agri_stop("Complete factorial treatment grid required.")
  blocks <- .sb_keys(data,c(environment,block)); groups <- split(seq_len(nrow(data)),en$id)
  if (length(groups)<2L) .agri_stop("At least two environments required.")
  for (i in groups) {
    .sb_complete(blocks$id[i],ce$id[i])
    if (length(unique(ce$id[i]))!=k) .agri_stop("All environments must contain every treatment cell.")
  }
  # Equal environment weighting, with ranks computed within each environment.
  stat <- function(i) .sb_rank(data[[response]][i],ce$id[i],k)
  E <- vapply(groups,stat,numeric(k)); point <- rowMeans(E)
  if (scope=="observed") {
    plans <- lapply(groups,function(i) .agri_boot_plan(data.frame(block=blocks$id[i]),"cluster",cluster="block"))
    draw <- function() rowMeans(vapply(seq_along(groups),function(j) stat(groups[[j]][.agri_boot_draw(plans[[j]])$indices]),numeric(k)))
    label <- "fixed observed environments; independent complete blocks within environment; equal environment weight"
  } else {
    plan <- .agri_boot_plan(data.frame(env=seq_along(groups)),"cases")
    draw <- function() rowMeans(E[,.agri_boot_draw(plan)$indices,drop=FALSE])
    label <- "independent sampled environments; whole environment estimates; equal environment weight; no second resampling level"
  }
  meta <- ce$grid; meta$estimand <- "mean of environment-specific equal-cell relative effects"
  a <- .sb_run(point,draw,meta,label,B,level,seed,parallel,min_valid,keep_replicates)
  a$environment_effects <- cbind(ce$grid,as.data.frame(E)); a$environment_labels <- en$grid
  a
}

#' @export
agri_multivariate_bootstrap <- function(data, responses, factors, block=NULL, simultaneous=FALSE, B=1999L, level=.95, seed=1, parallel=FALSE, min_valid=.8, keep_replicates=FALSE) {
  .sb_check(data,responses,c(factors,block))
  if (length(responses)<2L || length(block)>1L) .agri_stop("At least two responses and at most one complete block identifier required.")
  ce <- .sb_keys(data,factors); k <- nrow(ce$grid)
  if (k<2L || k!=prod(vapply(data[factors],function(v) length(unique(v)),integer(1)))) .agri_stop("Complete factorial treatment grid required.")
  if (is.null(block)) {
    plan <- .agri_boot_plan(data.frame(cell=ce$id),"stratified",strata="cell")
    scope <- "independent units within fixed treatment cells; joint response vectors"
  } else {
    .sb_complete(.sb_keys(data,block)$id,ce$id)
    plan <- .agri_boot_plan(data,"cluster",cluster=block)
    scope <- "independent complete blocks; joint response vectors"
  }
  stat <- function(i) unlist(lapply(responses,function(r) .sb_rank(data[[r]][i],ce$id[i],k)),use.names=FALSE)
  meta <- do.call(rbind,lapply(responses,function(r) {g <- ce$grid; g$response_name <- r; g$estimand <- "equal-cell relative marginal effect"; g}))
  a <- .sb_run(stat(seq_len(nrow(data))),function() stat(.agri_boot_draw(plan)$indices),meta,scope,B,level,seed,parallel,min_valid,TRUE)
  good <- a$replicates[,a$diagnostics$status=="valid",drop=FALSE]
  a$covariance <- stats::cov(t(good))
  if (isTRUE(simultaneous)) {
    z <- .agri_fixed_max_band(a$table$estimate,good,level)
    a$table$lower <- z$lower; a$table$upper <- z$upper
    a$table$ci_method <- "simultaneous centered fixed-scale maximum deviation"
    a$table$adjustment_family <- "all response by cell targets"
  }
  if (!isTRUE(keep_replicates)) a$replicates <- NULL
  a
}
