# One contrast matrix for every direction, all evaluated on the same replicates.
.factorial_boot_matrix <- function(grid,vars,factors) {
  cells <- as.character(.interaction_key(grid,vars))
  n <- sum(vapply(factors,function(v) nrow(grid)/length(unique(grid[[v]]))*choose(length(unique(grid[[v]])),2),numeric(1)))
  if(!is.finite(n) || n>5000 || n*nrow(grid)>2e7) .agri_stop("Factorial contrast family too large.")
  C <- matrix(0,as.integer(n),nrow(grid)); colnames(C) <- cells
  meta <- vector("list",nrow(C)); k <- 0L
  for(v in factors) {
    st <- .interaction_key(grid,setdiff(vars,v))
    for(s in levels(st)) {
      ii <- which(st==s); cmb <- utils::combn(ii,2L,simplify=FALSE)
      for(pair in cmb) {
        k <- k+1L; C[k,pair] <- c(1,-1)
        meta[[k]] <- data.frame(comparison_factor=v,stratum=s,
          group1=as.character(grid[[v]][pair[1]]),group2=as.character(grid[[v]][pair[2]]),
          cell1=cells[pair[1]],cell2=cells[pair[2]],stringsAsFactors=FALSE)
      }
    }
  }
  stopifnot(k==nrow(C)); rownames(C) <- paste0("C",seq_len(k))
  list(C=C,metadata=do.call(rbind,meta))
}

#' Joint bootstrap for directional simple factorial contrasts
#' @export
agri_factorial_bootstrap <- function(x,factors=NULL,estimand=c("unweighted","weighted"),
                                     scope=c("global","direction","stratum"),
                                     B=1999L,level=.95,seed=1,parallel=FALSE,
                                     min_valid=.8,keep_replicates=FALSE) {
  if(!inherits(x,"agri_rank_fit")) .agri_stop("`x` must be an agri_rank_fit.")
  .pairwise_generic_guard(x); estimand <- match.arg(estimand); scope <- match.arg(scope)
  vars <- x$design$predictors; factors <- factors %||% vars
  if(length(vars)<2L || !.agri_full_factorial(x$design)) .agri_stop("A complete factorial model is required.")
  if(!is.character(factors) || !length(factors) || anyNA(factors) || anyDuplicated(factors) || !all(factors %in% vars))
    .agri_stop("Unknown or duplicate comparison factors.")
  grid <- .inference_grid(x$design$data,vars)
  m <- .factorial_boot_matrix(grid,vars,factors)
  direction <- match(m$metadata$comparison_factor,factors)
  family <- switch(scope,global=rep("all",nrow(m$C)),direction=as.character(direction),
    stratum=as.character(interaction(direction,m$metadata$stratum,drop=TRUE)))
  z <- .effect_boot_joint(x,m$C,estimand,B,seed,parallel,min_valid,level)
  ans <- .effect_boot_table(z,level,"simultaneous",family)
  for(nm in names(m$metadata)) ans[[nm]] <- m$metadata[[nm]]
  ans$adjustment_scope <- scope
  ans$adjustment <- "centered fixed-scale bootstrap maximum statistic"
  if(isTRUE(keep_replicates)) attr(ans,"replicates") <- z$draws
  ans
}
