
.cld_symbols <- function(n, direction) {
  alphabet <- switch(as.character(direction),"1"=letters,"2"=LETTERS,
    "3"=intToUtf8(c(945:961,963:969),multiple=TRUE),
    .agri_stop("Only three comparison directions supported."))
  # Unambiguous space-delimited tokens; after one cycle use a numeric suffix.
  i <- seq_len(n)-1L; cycle <- i %/% length(alphabet)
  paste0(alphabet[i %% length(alphabet)+1L],ifelse(cycle==0L,"",cycle+1L))
}
.cld_tokens <- function(mem,direction) {
  symbols <- .cld_symbols(ncol(mem),direction)
  setNames(apply(mem,1L,function(row) paste(symbols[row],collapse=" ")),rownames(mem))
}
.factorial_cld_grid <- function(grid,pr,vars,alpha) {
  if(!all(c("comparison_factor","stratum","group1","group2","p_adjusted")%in%names(pr)) ||
     anyNA(pr$comparison_factor)||!setequal(pr$comparison_factor,vars)||anyNA(pr$stratum))
    .agri_stop("Comparison directions or strata do not match the factorial grid.")
  result <- grid
  for(k in seq_along(vars)) {
    v <- vars[k]; by <- setdiff(vars,v); st <- as.character(.interaction_key(grid,by))
    q <- pr[pr$comparison_factor==v,,drop=FALSE]
    if(!setequal(q$stratum,st)) .agri_stop("Missing or unknown conditioning strata.")
    lab <- rep(NA_character_,nrow(grid))
    for(s in unique(st)) {
      idx <- which(st==s); grp <- as.character(grid[[v]][idx]); sub <- q[q$stratum==s,,drop=FALSE]
      if("adjustment_family"%in%names(sub) && (anyNA(sub$adjustment_family)||length(unique(sub$adjustment_family))!=1L))
        .agri_stop("Pairwise decisions mix adjustment families within a stratum.")
      m <- .cld_matrix(sub,grp,alpha,"p_adjusted")
      lab[idx] <- unname(.cld_tokens(.cld_verified_membership(m)$membership,k)[grp])
    }
    result[[paste0("letter_",k)]] <- lab
  }
  result
}
#' Directional letters for categorical factorials
#' @export
agri_factorial_cld <- function(x,method=c("auto","wilcoxon","artc"),adjust="holm",
                               scope=c("global","direction","stratum"),alpha=.05) {
  if(!inherits(x,"agri_rank_fit")) .agri_stop("An agri_rank_fit is required.")
  .inference_probability(alpha,"alpha"); method <- match.arg(method); scope <- match.arg(scope)
  vars <- x$design$predictors; dat <- x$design$data
  if(!length(vars)%in%c(2L,3L)) .agri_stop("Requires two or three categorical factors.")
  reserved <- c("letter_1","letter_2","letter_3","letters_combined","cell","n","median","q1","q3","display",".x",".g",".facet",".y",".lab")
  if(any(vars%in%reserved)) .agri_stop("Rename treatment factors that collide with output columns.")
  if(any(!is.finite(dat[[x$response]]))) .agri_stop("Complete finite responses are required for this display.")
  grid <- .inference_grid(dat,vars)
  pr <- agri_factorial_pairs(x,method=method,adjust=adjust,scope=scope)
  tab <- .factorial_cld_grid(grid,pr,vars,alpha)
  key <- as.character(.interaction_key(grid,vars)); obs <- as.character(.interaction_key(dat,vars))
  yy <- split(dat[[x$response]],factor(obs,levels=key)); tab$cell <- key
  tab$n <- lengths(yy); tab$median <- vapply(yy,stats::median,numeric(1))
  tab$q1 <- vapply(yy,function(z) unname(stats::quantile(z,.25)),numeric(1))
  tab$q3 <- vapply(yy,function(z) unname(stats::quantile(z,.75)),numeric(1))
  cols <- paste0("letter_",seq_along(vars)); tab$letters_combined <- apply(tab[cols],1L,paste,collapse=" | ")
  caption <- paste0(paste(paste(vars,c("lowercase","uppercase","Greek")[seq_along(vars)],sep=": "),collapse="; "),
    ". Compare letters only within the same direction and fixed levels of all other factors. Shared letters indicate failure to reject, not equivalence. Observed medians and quartiles are descriptive; letters use ",unique(pr$comparison_route),
    "; adjustment: ",adjust,"; scope: ",scope,"; alpha: ",alpha,".")
  structure(list(table=tab,comparisons=pr,factors=vars,alpha=alpha,adjustment=adjust,scope=scope,
    caption=caption,response=x$response,observed=data.frame(cell=obs,value=dat[[x$response]])),class="agri_factorial_cld")
}
