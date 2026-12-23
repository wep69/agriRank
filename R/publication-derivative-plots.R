#' Plot stored derivatives or finite differences
#' @export
agri_derivative_plot <- function(x,predictor,predictor_unit=NULL,derivative_unit=NULL,interval_label=NULL) {
  tab <- if(is.data.frame(x)) x else x$table
  if(!is.character(predictor)||length(predictor)!=1L||is.na(predictor)||predictor %in% c("derivative","lower","upper")) .agri_stop("Specify a distinct numeric predictor column.")
  .pub_check_frame(tab,c(predictor,"derivative"))
  if(!is.numeric(tab[[predictor]])||!is.numeric(tab$derivative)||any(!is.finite(c(tab[[predictor]],tab$derivative)))||anyDuplicated(tab[[predictor]])||nrow(tab)<2L) .agri_stop("A single finite derivative curve with distinct evaluated predictor values is required.")
  d <- data.frame(.x=tab[[predictor]],derivative=tab$derivative)
  band <- any(c("lower","upper")%in%names(tab))
  if(band) {
    .pub_limits(tab); d$lower <- tab$lower; d$upper <- tab$upper
    if(is.null(interval_label)&&is.list(x)&&!is.data.frame(x)) interval_label <- x$method
    if(!is.character(interval_label)||length(interval_label)!=1L||is.na(interval_label)||!nzchar(interval_label)) .agri_stop("Specify the stored interval method and confidence level, when known.")
  } else if(!is.null(interval_label)) .agri_stop("No stored interval limits.")
  d <- d[order(d$.x),,drop=FALSE]
  g <- ggplot2::ggplot(d,ggplot2::aes(x=.x,y=derivative))+ggplot2::geom_hline(yintercept=0,linetype="dashed",colour="grey45")
  if(band) g <- g+ggplot2::geom_ribbon(ggplot2::aes(ymin=lower,ymax=upper),fill="#0072B2",alpha=.16)
  g+ggplot2::geom_line(colour="#0072B2",linewidth=.8)+ggplot2::geom_point(colour="#0072B2",size=1.4)+
    ggplot2::labs(x=.pub_axis(predictor,predictor_unit),y=.pub_axis("Derivative",derivative_unit),subtitle=interval_label,
       caption=.pub_caption("Stored derivative on the evaluated grid. Zero is a reference, not a test. No critical point or continuous-domain inference is computed."))+.pub_plot_theme()
}
