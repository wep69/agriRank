.pub_plot_theme <- function() agri_theme(base_size=12,legend_position="bottom")+
  ggplot2::theme(plot.caption=ggplot2::element_text(hjust=0,size=9),plot.caption.position="plot")
.pub_caption <- function(z) paste(strwrap(z,width=100),collapse="\n")
.pub_axis <- function(label,unit) if(is.null(unit)) label else paste0(label," (",unit,")")
.pub_check_frame <- function(d,cols) {
  if(!is.data.frame(d)||!nrow(d)||!all(cols%in%names(d))) .agri_stop("Required plot columns are absent or data are empty.")
}
.pub_limits <- function(d) {
  .pub_check_frame(d,c("lower","upper"))
  if(!is.numeric(d$lower)||!is.numeric(d$upper)||any(!is.finite(d$lower)|!is.finite(d$upper)|d$lower>d$upper)) .agri_stop("Complete, finite, ordered interval limits are required.")
}
#' Distributions with individual observations and descriptive summaries
#' @export
agri_distribution_plot <- function(data,response,group,facet=NULL,style=c("box","violin","points"),response_unit=NULL,seed=1L) {
  style <- match.arg(style)
  if(!is.character(response)||length(response)!=1L||!is.character(group)||length(group)!=1L||(!is.null(facet)&&(!is.character(facet)||length(facet)!=1L))||anyNA(c(response,group,facet))||anyDuplicated(c(response,group,facet))) .agri_stop("Supply distinct response, group and optional facet columns.")
  .pub_check_frame(data,c(response,group,facet))
  if(!is.numeric(data[[response]])||anyNA(data[c(group,facet)])) .agri_stop("Numeric response and complete group identifiers required.")
  ok <- is.finite(data[[response]]); if(!any(ok)) .agri_stop("No finite observations.")
  d <- data.frame(.x=factor(data[[group]][ok]),.y=data[[response]][ok],.facet=if(is.null(facet)) "all" else factor(data[[facet]][ok]))
  if(style=="violin"&&any(vapply(split(d$.y,interaction(d$.x,d$.facet,drop=TRUE)),function(v) length(v)<2L||length(unique(v))<2L,logical(1)))) .agri_stop("Violin density needs at least two distinct values in each displayed group; use box or points.")
  g <- ggplot2::ggplot(d,ggplot2::aes(x=.x,y=.y))
  if(style=="violin") g <- g+ggplot2::geom_violin(fill="grey90",trim=TRUE,scale="width")
  if(style=="box") g <- g+ggplot2::geom_boxplot(width=.5,outlier.shape=NA,fill="grey94")
  g <- g+ggplot2::geom_point(position=ggplot2::position_jitter(width=.13,height=0,seed=seed),alpha=.55,size=1.7)+
    ggplot2::stat_summary(fun=stats::median,geom="point",shape=23,size=3,fill="white",colour="black")+
    ggplot2::labs(x=group,y=.pub_axis(response,response_unit),caption=.pub_caption(paste0("Observed rows; diamond = median. Non-finite responses omitted: ",sum(!ok),". Descriptive, not model-adjusted or an inferential interval.")))
  if(!is.null(facet)) g <- g+ggplot2::facet_wrap(~.facet,labeller=ggplot2::as_labeller(function(z) paste0(facet," = ",z)))
  g+.pub_plot_theme()
}
