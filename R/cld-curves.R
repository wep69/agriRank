
#' Letters for selected doses based on simultaneous curve differences
#' @export
agri_np_curve_cld <- function(object,predictor,group,fixed=list(),n=50L,indices=NULL,
                               B=1999L,level=.95,seed=1,min_valid=.8) {
  if(!is.numeric(B)||length(B)!=1L||!is.finite(B)||B<2||B!=floor(B)) .agri_stop("Positive bootstrap replication count required.")
  if(any(c(predictor,group,names(fixed))%in%c("fit","lower","upper",".x",".g",".lab"))) .agri_stop("Rename predictors colliding with curve output columns.")
  z <- agri_np_group_curves(object,predictor,group,fixed,n,B,level,seed,min_valid)
  doses <- sort(unique(z$curves[[predictor]])); lev <- unique(as.character(z$curves[[group]]))
  if(is.null(indices)) indices <- unique(c(1L,ceiling(length(doses)/2),length(doses)))
  if(!is.numeric(indices)||!length(indices)||any(!is.finite(indices)|indices!=floor(indices)|indices<1|indices>length(doses))||anyDuplicated(indices))
    .agri_stop("Indices must select distinct evaluated grid points.")
  out <- lapply(sort(indices),function(i) {
    dose <- doses[i]; q <- z$contrasts[z$contrasts$predictor==dose,,drop=FALSE]
    if(!all(c("lower","upper")%in%names(q))||any(!is.finite(q$lower)|!is.finite(q$upper)|q$lower>q$upper))
      .agri_stop("Complete finite simultaneous contrast limits required.")
    # Encode band exclusion as a decision, not as a reported p-value.
    q$.decision <- ifelse(q$lower>0|q$upper<0,0,1)
    m <- .cld_matrix(q,lev,1-level,".decision")
    lab <- .cld_tokens(.cld_verified_membership(m)$membership,1L)
    ix <- which(z$curves[[predictor]]==dose)
    data.frame(dose=dose,group=as.character(z$curves[[group]][ix]),fit=z$curves$fit[ix],
               lower=z$curves$lower[ix],upper=z$curves$upper[ix],letter=unname(lab[as.character(z$curves[[group]][ix])]),stringsAsFactors=FALSE)
  })
  structure(list(table=do.call(rbind,out),curves=z$curves,contrasts=z$contrasts,predictor=predictor,group=group,
    fixed=fixed,level=level,bootstrap=z$bootstrap,caption=paste0("Exploratory: letters summarize exclusion of zero from the ",100*level,
    "% joint band of pairwise curve differences. Compare only at the same evaluated dose. Curve bands and contrast bands are separate families. No equivalence, no continuous-domain or global interaction test.")),class="agri_curve_cld")
}
