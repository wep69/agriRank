# Explicit family handling and ART-C contrasts --------------------------------
.inference_probability <- function(x, name) {
  if (!is.numeric(x) || length(x) != 1L || !is.finite(x) || x <= 0 || x >= 1)
    .agri_stop(sprintf("`%s` must lie strictly between zero and one.", name))
  invisible(TRUE)
}

.inference_adjust <- function(p, adjust, family = rep("all", length(p))) {
  if (!is.character(adjust) || length(adjust) != 1L || is.na(adjust) ||
      !adjust %in% stats::p.adjust.methods) .agri_stop("Unknown multiplicity adjustment.")
  if (length(family) != length(p) || anyNA(family) || any(!is.na(p) & (!is.finite(p) | p < 0 | p > 1)))
    .agri_stop("Invalid p-values or family identifiers.")
  ans <- rep(NA_real_, length(p))
  for (i in split(seq_along(p), family)) ans[i] <- stats::p.adjust(p[i], method=adjust, n=length(i))
  ans
}

# Full factorial grid with stable, collision-checked labels.
.inference_grid <- function(dat, vars) {
  if (!length(vars) || !all(vars %in% names(dat)) || anyNA(dat[vars]))
    .agri_stop("Missing treatment variables or identifiers.")
  groups <- lapply(dat[vars], function(z) levels(droplevels(.safe_factor(z))))
  if (any(lengths(groups) < 2L)) .agri_stop("Each treatment factor needs two or more levels.")
  if (any(vapply(groups, function(z) any(grepl("::",z,fixed=TRUE)),logical(1))))
    .agri_stop("Treatment labels containing '::' are not supported by this cell-label interface.")
  if (prod(as.double(lengths(groups))) > 10000) .agri_stop("Factorial grid exceeds 10000 cells; request a smaller analysis.")
  grid <- expand.grid(groups, KEEP.OUT.ATTRS=FALSE, stringsAsFactors=FALSE)
  id <- as.character(.interaction_key(grid,vars)); obs <- as.character(.interaction_key(dat,vars))
  if (anyDuplicated(id) || !setequal(id,obs)) .agri_stop("A complete crossed treatment grid is required.")
  # Use exactly the cell order used by agri_contrast().
  grid <- grid[match(levels(.interaction_key(dat,vars)),id),,drop=FALSE]
  rownames(grid) <- NULL
  grid
}

.full_art_term <- function(x) {
  vars <- x$design$predictors
  tt <- .term_labels(x$design$formula)
  ok <- vapply(tt, function(z) setequal(all.vars(stats::as.formula(paste("~",z))),vars),logical(1))
  if (sum(ok) != 1L || !inherits(x$engine$raw,"art")) .agri_stop("A full factorial ART fit is required.")
  tt[ok]
}

# Build ART-C contrasts on the full cell grid; keep the fitted random effects.
# Restrict to designs covered by the current adapter and avoid inferring a
# mapping from printed contrast labels (which can contain hyphens).
.artc_pairs <- function(x, by, factor, adjust, level) {
  .require_pkg("ARTool","ART-C contrasts"); .require_pkg("emmeans","ART-C contrasts")
  .inference_probability(level,"level")
  if (!identical(tolower(x$method),"art")) .agri_stop("ART-C requires an ART fit.")
  d <- x$design; vars <- d$predictors
  if (!d$design %in% c("crd","factorial","rcbd") || length(d$subject) || length(d$environment) ||
      length(d$block)>1L || length(intersect(vars,d$quantitative)))
    .agri_stop("ART-C adapter currently supports independent or single-block-stratum categorical designs only.")
  spec <- .pairwise_spec(vars,by,factor)
  term <- .full_art_term(x); raw <- x$engine$raw; dat <- raw$data
  if (!is.data.frame(dat) || !all(c(vars,x$response) %in% names(dat)) || any(!is.finite(dat[[x$response]])))
    .agri_stop("ART-C requires complete original fitted data.")
  grid <- .inference_grid(dat,vars); key <- as.character(.interaction_key(grid,vars))
  fit <- ARTool::artlm.con(raw,term)
  mf <- stats::model.frame(fit)
  concat <- paste(all.vars(stats::as.formula(paste("~",term))),collapse="")
  if ((length(vars)>1L && concat %in% names(dat)) || !concat %in% names(mf) ||
      nrow(mf)!=nrow(dat) || !setequal(rownames(mf),rownames(dat)))
    .agri_stop("Cannot establish an unambiguous ART-C model-to-cell mapping.")
  orig <- as.character(.interaction_key(dat[match(rownames(mf),rownames(dat)),,drop=FALSE],vars))
  mapping <- unique(data.frame(key=orig,backend=as.character(mf[[concat]]),stringsAsFactors=FALSE))
  if (anyNA(mapping) || anyDuplicated(mapping$key) || anyDuplicated(mapping$backend) || !setequal(key,mapping$key))
    .agri_stop("ART-C concatenated cell labels are ambiguous.")
  em <- emmeans::emmeans(fit, specs=concat)
  emtab <- as.data.frame(em)
  idx <- match(mapping$backend[match(key,mapping$key)],as.character(emtab[[concat]]))
  if (length(idx)!=nrow(emtab) || anyNA(idx) || anyDuplicated(idx)) .agri_stop("Cannot align ART-C marginal means with treatment cells.")
  strata <- .interaction_key(grid,spec$by); grp <- as.character(.interaction_key(grid,spec$compare))
  ncontr <- sum(choose(as.numeric(table(strata)),2L))
  if (!is.finite(ncontr) || ncontr>5000 || ncontr*nrow(emtab)>2e7)
    .agri_stop("ART-C family too large; restrict the requested contrasts.")
  coeff <- list(); meta <- list()
  for (s in levels(strata)) {
    ii <- which(strata==s)
    for (pair in utils::combn(ii,2L,simplify=FALSE)) {
      k <- length(coeff)+1L; v <- numeric(nrow(emtab)); v[idx[pair]] <- c(1,-1)
      coeff[[k]] <- v
      meta[[k]] <- data.frame(stratum=s,group1=grp[pair[1]],group2=grp[pair[2]],cell1=key[pair[1]],cell2=key[pair[2]],stringsAsFactors=FALSE)
    }
  }
  if (!length(coeff)) .agri_stop("No pairwise contrasts requested.")
  names(coeff) <- paste0("C",seq_along(coeff))
  con <- emmeans::contrast(em,method=coeff,adjust="none")
  z <- as.data.frame(summary(con,infer=c(TRUE,TRUE),level=level,adjust="none"))
  if (!identical(as.character(z$contrast),names(coeff))) .agri_stop("Unexpected ART-C contrast ordering.")
  lo <- intersect(c("lower.CL","asymp.LCL"),names(z)); hi <- intersect(c("upper.CL","asymp.UCL"),names(z))
  if (!length(lo) || !length(hi) || !all(c("estimate","SE","p.value") %in% names(z))) .agri_stop("Unexpected ART-C summary format.")
  out <- cbind(do.call(rbind,meta),data.frame(estimate=z$estimate,SE=z$SE,lower=z[[lo[1]]],upper=z[[hi[1]]],p_value=z$p.value))
  out$p_adjusted <- .inference_adjust(out$p_value,adjust)
  out$adjustment <- adjust; out$adjustment_scope <- "all requested strata"
  out$family_id <- "ART-C requested pairwise family"; out$method <- "ART-C (aligned ranks)"
  out$estimand <- "difference of ART-C aligned-rank means (not raw units)"
  out$ci_method <- "pointwise, unadjusted"; out$ci_level <- level
  out$status <- ifelse(is.finite(out$p_value),"ok","non-estimable")
  out
}


#' All directional simple comparisons from a full categorical factorial
#' @export
agri_factorial_pairs <- function(x, factors=NULL, method=c("auto","wilcoxon","artc"),
                                 adjust="holm", scope=c("global","direction","stratum"), level=.95) {
  if (!inherits(x,"agri_rank_fit")) .agri_stop("`x` must be an agri_rank_fit.")
  method <- match.arg(method); scope <- match.arg(scope)
  if (method=="auto") method <- if (identical(tolower(x$method),"art")) "artc" else "wilcoxon"
  if (inherits(x$engine,"agri_incomplete_wild")) .agri_stop("Native simultaneous wild comparisons cannot be re-adjusted as raw p-values by this adapter.")
  .pairwise_generic_guard(x)
  vars <- x$design$predictors; dat <- x$design$data
  if (length(vars)<2L || !.agri_full_factorial(x$design)) .agri_stop("A complete factorial model with two or more categorical factors is required.")
  grid <- .inference_grid(dat,vars)
  factors <- factors %||% vars
  if (!is.character(factors) || !length(factors) || anyNA(factors) || anyDuplicated(factors) || !all(factors %in% vars))
    .agri_stop("Unknown or duplicate requested comparison factors.")
  out <- lapply(factors,function(v) {
    q <- agri_pairs(x,factor=v,method=method,adjust="none",level=level)
    expected <- nrow(grid)/length(unique(grid[[v]]))*choose(length(unique(grid[[v]])),2L)
    if (nrow(q)!=expected) .agri_stop("Incomplete directional pair family; no joint display is admissible.")
    q$comparison_factor <- v
    q$family_id <- paste(v,q$stratum,sep=" | ")
    q
  })
  ans <- do.call(rbind,out); rownames(ans) <- NULL
  # Family keys use numeric group indices rather than user labels.
  direction <- match(ans$comparison_factor,factors)
  stratum_id <- interaction(direction,ans$stratum,drop=TRUE)
  fam <- switch(scope,global=rep("all",nrow(ans)),direction=as.character(direction),stratum=as.character(stratum_id))
  ans$p_adjusted <- .inference_adjust(ans$p_value,adjust,fam)
  ans$adjustment <- adjust; ans$adjustment_scope <- scope
  ans$adjustment_family <- fam; ans$comparison_route <- method
  ans
}

# Construct tensor products of pairwise differences, conditional on all
# other treatment factors. These are interaction contrasts, not simple effects.
.interaction_matrix <- function(grid, vars, factors) {
  by <- setdiff(vars,factors); st <- .interaction_key(grid,by)
  lev <- lapply(grid[factors],unique)
  np <- prod(vapply(lev,function(v) choose(length(v),2L),numeric(1))) * nlevels(st)
  if (!is.finite(np) || np>5000 || np*nrow(grid)>2e7) .agri_stop("Interaction contrast family too large; restrict the requested factors or levels.")
  pairs <- lapply(lev,function(v) utils::combn(v,2L,simplify=FALSE))
  ix <- expand.grid(lapply(pairs,seq_along),KEEP.OUT.ATTRS=FALSE)
  C <- matrix(0,nrow=as.integer(np),ncol=nrow(grid)); labs <- character(nrow(C)); k <- 0L
  for (s in levels(st)) for (j in seq_len(nrow(ix))) {
    v <- as.numeric(st==s); desc <- character(length(factors))
    for (i in seq_along(factors)) {
      pair <- pairs[[i]][[ix[j,i]]]; g <- grid[[factors[i]]]
      v <- v*((g==pair[1])-(g==pair[2]))
      desc[i] <- paste0(factors[i],"[",pair[1]," vs ",pair[2],"]")
    }
    k <- k+1L; C[k,] <- v; labs[k] <- paste0("I",k," | ",s," | ",paste(desc,collapse=" x "))
  }
  dimnames(C) <- list(labs,as.character(.interaction_key(grid,vars)))
  C
}

#' Factorial interaction contrasts (differences of differences)
#' @export
agri_interaction <- function(x, factors=NULL, B=NULL, seed=NULL, adjust="holm", level=.95) {
  if (!inherits(x,"agri_rank_fit")) .agri_stop("`x` must be an agri_rank_fit.")
  .pairwise_generic_guard(x); .inference_probability(level,"level")
  vars <- x$design$predictors; factors <- factors %||% vars
  if (!is.character(factors) || length(factors)<2L || anyNA(factors) || anyDuplicated(factors) || !all(factors %in% vars))
    .agri_stop("Select at least two distinct declared treatment factors.")
  if (!.agri_full_factorial(x$design)) .agri_stop("A complete factorial model is required.")
  grid <- .inference_grid(x$design$data,vars)
  if (identical(tolower(x$method),"art")) {
    if (!setequal(factors,vars)) .agri_stop("For ART, this adapter currently tests the full interaction only; conditional lower-order ART interactions require a separately validated construction.")
    .require_pkg("ARTool","ART interaction contrasts"); .require_pkg("emmeans","ART interaction contrasts")
    term <- .full_art_term(x)
    if (!is.null(B) || !is.null(seed)) .agri_warn("ART interaction contrasts do not use bootstrap B or seed.")
    con <- ARTool::art.con(x$engine$raw,term,interaction=TRUE,adjust="none")
    z <- as.data.frame(summary(con,infer=c(TRUE,TRUE),level=level,adjust="none"))
    if (!all(c("estimate","SE","p.value") %in% names(z))) .agri_stop("Unexpected ART interaction summary format.")
    z$p_value <- z$p.value; z$p_adjusted <- .inference_adjust(z$p_value,adjust)
    z$estimand <- "interaction of ART aligned ranks, not raw units"
    z$ci_method <- "pointwise, unadjusted"; z$ci_level <- level
    z$adjustment <- adjust; z$adjustment_scope <- "all requested interaction contrasts"
    z$interaction_term <- term; z$status <- ifelse(is.finite(z$p_value),"ok","non-estimable")
    return(z)
  }
  C <- .interaction_matrix(grid,vars,factors)
  z <- agri_contrast(x,C,B=B,seed=seed,adjust=adjust,level=level)
  z$interaction_term <- paste(factors,collapse=":")
  z
}
