#' Plot a stored bootstrap ledger or explicitly supplied draws
#' @export
agri_bootstrap_plot <- function(x,what=c("status","sequence","distribution"),estimate=NULL,target=NULL,bins=30L) {
  what <- match.arg(what)
  if(what=="distribution") {
    if(!is.numeric(x)||!is.null(dim(x))||length(x)<2L) .agri_stop("Supply a numeric vector of draws for one identified target.")
    if(!is.character(target)||length(target)!=1L||is.na(target)||!nzchar(target)) .agri_stop("Identify the bootstrap target.")
    if(!is.numeric(bins)||length(bins)!=1L||!is.finite(bins)||bins<1L||bins!=floor(bins)) .agri_stop("bins must be a positive integer.")
    ok <- is.finite(x); if(sum(ok)<2L) .agri_stop("At least two finite draws required.")
    if(!is.null(estimate)&&(!is.numeric(estimate)||length(estimate)!=1L||!is.finite(estimate))) .agri_stop("Estimate must be one finite number.")
    d <- data.frame(value=x[ok]); g <- ggplot2::ggplot(d,ggplot2::aes(x=value))+ggplot2::geom_histogram(bins=bins,fill="#0072B2",colour="white")
    if(!is.null(estimate)) g <- g+ggplot2::geom_vline(xintercept=estimate,linetype="dashed")
    return(g+ggplot2::labs(x=target,y="Replicates",caption=.pub_caption(paste0("Finite draws: ",sum(ok)," of ",length(x),"; omitted: ",sum(!ok),". Descriptive distribution; no inference or convergence certificate.")))+.pub_plot_theme())
  }
  if(!is.null(estimate)||!is.null(target)) .agri_stop("estimate and target apply only to distribution plots.")
  ledger <- if(is.data.frame(x)&&all(c("replicate","status")%in%names(x))) x else if(is.data.frame(x)) attr(x,"diagnostics") else if(is.list(x)) x$diagnostics %||% x$bootstrap$diagnostics else NULL
  .pub_check_frame(ledger,c("replicate","status"))
  if(!is.numeric(ledger$replicate)||any(!is.finite(ledger$replicate)|ledger$replicate<1|ledger$replicate!=floor(ledger$replicate))||anyDuplicated(ledger$replicate)||anyNA(ledger$status)||any(!nzchar(as.character(ledger$status)))) .agri_stop("Invalid replication identifiers or statuses.")
  d <- data.frame(replicate=ledger$replicate,status=factor(ledger$status),.warning=if("warnings"%in%names(ledger)) !is.na(ledger$warnings)&nzchar(as.character(ledger$warnings)) else FALSE)
  cap <- paste0("Stored ledger: ",nrow(d)," records; warnings recorded: ",sum(d$.warning),". Status indicates recorded computational outcome, not inferential validity or convergence.")
  if(what=="status") {
    g <- ggplot2::ggplot(d,ggplot2::aes(x=status))+ggplot2::geom_bar(fill="#0072B2")+ggplot2::labs(x="Recorded status",y="Replicates")+ggplot2::coord_flip()
  } else {
    g <- ggplot2::ggplot(d,ggplot2::aes(x=replicate,y=status,shape=.warning))+ggplot2::geom_point(alpha=.7)+ggplot2::labs(x="Replication ID",y="Recorded status",shape="Warning recorded")
  }
  g+ggplot2::labs(caption=.pub_caption(cap))+.pub_plot_theme()
}
