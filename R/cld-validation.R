
# Construct a complete pairwise rejection matrix with explicit expected groups.
.cld_matrix <- function(pr, groups, alpha=.05, p_col=NULL) {
  .inference_probability(alpha,"alpha")
  groups <- as.character(groups)
  if(length(groups)<2L || anyNA(groups) || any(!nzchar(groups)) || anyDuplicated(groups))
    .agri_stop("Invalid expected groups for a letter display.")
  if(!is.data.frame(pr) || !all(c("group1","group2") %in% names(pr)) ||
     nrow(pr)!=choose(length(groups),2L)) .agri_stop("A letter display needs all expected pairs.")
  if(is.null(p_col)) p_col <- intersect(c("p_adjusted","p_adjusted_maxT","p_value"),names(pr))[1L]
  if(length(p_col)!=1L || is.na(p_col) || !p_col %in% names(pr)) .agri_stop("No finite adjusted p-value is available for a letter display.")
  pv <- pr[[p_col]]
  if(!is.numeric(pv)||any(!is.finite(pv)|pv<0|pv>1)) .agri_stop("Undefined or invalid p-values; no finite adjusted p-value family is available.")
  i <- match(as.character(pr$group1),groups); j <- match(as.character(pr$group2),groups)
  if(anyNA(i)||anyNA(j)||any(i==j)||anyDuplicated(paste(pmin(i,j),pmax(i,j),sep=":")))
    .agri_stop("Duplicate, unknown, missing or self comparisons.")
  m <- matrix(FALSE,length(groups),length(groups),dimnames=list(groups,groups))
  m[cbind(i,j)] <- m[cbind(j,i)] <- pv<alpha
  m
}
.cld_verified_membership <- function(m) {
  .require_pkg("multcompView","compact letter displays")
  # Internal labels avoid punctuation in treatment names influencing the algorithm.
  safe <- m; dimnames(safe) <- list(as.character(seq_len(nrow(m))),as.character(seq_len(nrow(m))))
  z <- multcompView::multcompLetters(safe)
  mem <- z$LetterMatrix[match(rownames(safe),rownames(z$LetterMatrix)),,drop=FALSE]
  if(anyNA(mem)||any(rowSums(mem)<1L)||!all((tcrossprod(1L*mem)>0)==!m))
    .agri_stop("Letter membership failed the pairwise decision audit.")
  rownames(mem) <- rownames(m)
  list(membership=mem,legacy=setNames(unname(z$Letters[rownames(safe)]),rownames(m)))
}
