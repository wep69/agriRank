#' Forest plot for stored effects or contrasts
#' @export
agri_effect_plot <- function(data,label="target",reference=NULL,interval_label,estimate_unit=NULL,family=NULL,letters=NULL) {
  if(inherits(data,"agri_publication_table")) data <- data$raw
  if(missing(interval_label)||!is.character(interval_label)||length(interval_label)!=1L||is.na(interval_label)||!nzchar(interval_label)) .agri_stop("Specify the stored interval type and confidence level explicitly.")
  .pub_check_frame(data,c(label,"estimate","lower","upper",family,letters)); .pub_limits(data)
  if(!is.numeric(data$estimate)||any(!is.finite(data$estimate))||anyNA(data[c(label,family,letters)])) .agri_stop("Finite estimates and complete labels are required.")
  if(!is.null(reference)&&(!is.numeric(reference)||length(reference)!=1L||!is.finite(reference))) .agri_stop("Reference must be a finite scalar or NULL.")
  f <- if(is.null(family)) rep("all",nrow(data)) else as.character(data[[family]])
  # Avoid silently collapsing repeated labels into a single plotted row.
  if(anyDuplicated(data.frame(label=as.character(data[[label]]),family=f))) .agri_stop("Labels must be unique within each displayed family.")
  d <- data.frame(.y=factor(rev(seq_len(nrow(data))),levels=seq_len(nrow(data))),estimate=data$estimate,lower=data$lower,upper=data$upper,.facet=f,.label=as.character(data[[label]]),.lab=if(is.null(letters)) "" else as.character(data[[letters]]))
  labs <- stats::setNames(d$.label,as.character(d$.y))
  g <- ggplot2::ggplot(d,ggplot2::aes(x=estimate,y=.y))
  if(!is.null(reference)) g <- g+ggplot2::geom_vline(xintercept=reference,linetype=2,colour="grey50")
  g <- g+ggplot2::geom_errorbar(ggplot2::aes(xmin=lower,xmax=upper),orientation="y",width=.15)+ggplot2::geom_point(size=2.4)+
    ggplot2::scale_y_discrete(labels=labs)+ggplot2::labs(y=NULL,x=.pub_axis("Estimate",estimate_unit),subtitle=interval_label,
    caption=.pub_caption(paste("Stored estimates and limits; no new test or adjustment.",if(!is.null(letters)) "Letters are supplied results; compare only within their original family, not equivalence." else "Intervals need not contain the point estimate for every bootstrap method.")))
  if(!is.null(letters)) g <- g+ggplot2::geom_text(ggplot2::aes(x=upper,label=.lab),hjust=-.15,size=3)+ggplot2::scale_x_continuous(expand=ggplot2::expansion(mult=c(.05,.25)))
  if(!is.null(family)) g <- g+ggplot2::facet_wrap(~.facet,scales="free_y")
  g+.pub_plot_theme()
}
