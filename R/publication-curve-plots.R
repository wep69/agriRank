#' Regression curves from stored predictions and intervals
#' @export
agri_regression_plot <- function(x,predictor=NULL,group=NULL,observed=NULL,response=NULL,
                                 predictor_unit=NULL,response_unit=NULL,interval_label=NULL,facet=FALSE) {
  lab <- NULL; cap <- "Stored predictions; no refit or additional inference."
  response_name <- response %||% "Response"
  if(inherits(x,"agri_curve_cld")) {
    if((!is.null(predictor)&&!identical(predictor,x$predictor))||(!is.null(group)&&!identical(group,x$group))) .agri_stop("Use the predictor and group stored in the CLD.")
    predictor <- x$predictor; group <- x$group; d <- x$curves; lab <- x$table
    interval_label <- paste0(100*x$level,"% simultaneous curve band; exploratory"); cap <- x$caption
  } else if(inherits(x,c("agri_np_dose_growth","agri_np_plateau"))) {
    predictor <- if(inherits(x,"agri_np_plateau")) "dose" else "predictor"
    if(!is.null(group)) .agri_stop("Stored dose-growth and plateau objects contain one curve.")
    d <- x$curve; if(is.null(observed)) observed <- x$observed
    response <- "response"
    if(!is.null(x$bootstrap)) interval_label <- paste0(100*x$bootstrap$level,"% ",x$bootstrap$method)
    cap <- paste(cap,x$interpretation)
  } else if(is.data.frame(x)) {
    d <- x; if(is.null(predictor)) predictor <- attr(x,"predictor")
    if(is.null(interval_label)&&!is.null(attr(x,"level"))&&!is.null(attr(x,"band")))
      interval_label <- paste0(100*attr(x,"level"),"% ",attr(x,"band")," bootstrap band")
  } else .agri_stop("Supply stored curve predictions, a dose-growth, plateau or curve CLD object.")
  if(!is.character(predictor)||length(predictor)!=1L||anyNA(predictor)||(!is.null(group)&&(!is.character(group)||length(group)!=1L))||anyNA(group)||anyDuplicated(c(predictor,group,"fit","lower","upper"))) .agri_stop("Specify distinct predictor and optional group columns.")
  .pub_check_frame(d,c(predictor,group,"fit"))
  if(!is.numeric(d[[predictor]])||!is.numeric(d$fit)||any(!is.finite(c(d[[predictor]],d$fit)))||anyNA(d[group])) .agri_stop("Finite numeric predictions and complete groups required.")
  has_band <- any(c("lower","upper")%in%names(d)); if(has_band) {
    .pub_limits(d)
    if(is.null(interval_label)||!is.character(interval_label)||length(interval_label)!=1L||is.na(interval_label)||!nzchar(interval_label)) .agri_stop("Specify the stored interval type and confidence level.")
  } else if(!is.null(interval_label)) .agri_stop("Interval label supplied without stored limits.")
  dd <- data.frame(.x=d[[predictor]],fit=d$fit,.g=if(is.null(group)) factor("all") else factor(d[[group]]))
  if(anyDuplicated(dd[c(".x",".g")])||any(table(dd$.g)<2L)) .agri_stop("Each curve needs at least two unique evaluated predictor values.")
  if(has_band) {dd$lower <- d$lower; dd$upper <- d$upper}
  dd <- dd[order(dd$.g,dd$.x),,drop=FALSE]; lev <- levels(dd$.g)
  if(length(lev)>8L) .agri_stop("At most eight curves per display; subset stored predictions by group.")
  g <- ggplot2::ggplot(dd,ggplot2::aes(x=.x,y=fit,colour=.g,group=.g))
  if(has_band) g <- g+ggplot2::geom_ribbon(ggplot2::aes(ymin=lower,ymax=upper,fill=.g),alpha=.16,colour=NA)
  if(!is.null(observed)) {
    if(!is.character(response)||length(response)!=1L||is.na(response)) .agri_stop("Specify observed response column.")
    .pub_check_frame(observed,c(predictor,group,response))
    if(!is.numeric(observed[[predictor]])||!is.numeric(observed[[response]])||anyNA(observed[group])) .agri_stop("Numeric observed response and predictor required.")
    gg <- if(is.null(group)) rep("all",nrow(observed)) else as.character(observed[[group]])
    if(!all(gg%in%lev)) .agri_stop("Observed groups do not match the stored curves.")
    ok <- is.finite(observed[[predictor]])&is.finite(observed[[response]])
    raw <- data.frame(.x=observed[[predictor]][ok],.y=observed[[response]][ok],.g=factor(gg[ok],levels=lev))
    g <- g+ggplot2::geom_point(data=raw,ggplot2::aes(x=.x,y=.y,colour=.g,shape=.g),inherit.aes=FALSE,alpha=.5,size=1.5)
    cap <- paste0(cap," Observed points as supplied; non-finite rows omitted: ",sum(!ok),".")
  }
  g <- g+ggplot2::geom_line(ggplot2::aes(linetype=.g),linewidth=.8)
  if(!is.null(lab)) {
    .pub_check_frame(lab,c("dose","group","fit","upper","letter"))
    ll <- data.frame(.x=lab$dose,.g=factor(lab$group,levels=lev),fit=lab$fit,upper=lab$upper,.lab=lab$letter)
    if(anyNA(ll)||any(!is.finite(c(ll$.x,ll$fit,ll$upper)))||anyDuplicated(ll[c(".x",".g")])) .agri_stop("Invalid stored curve letters.")
    idx <- vapply(seq_len(nrow(ll)),function(i) {
      j <- which(dd$.g==ll$.g[i]&dd$.x==ll$.x[i]); if(length(j)!=1L) NA_integer_ else j
    },integer(1))
    if(anyNA(idx)||!isTRUE(all.equal(ll$fit,dd$fit[idx],check.attributes=FALSE))||!isTRUE(all.equal(ll$upper,dd$upper[idx],check.attributes=FALSE))) .agri_stop("Letters do not align with stored curve points.")
    g <- g+ggplot2::geom_point(data=ll,size=2)+ggplot2::geom_text(data=ll,ggplot2::aes(y=upper,label=.lab),vjust=-.5,show.legend=FALSE,size=3)
    if(length(lev)>1L) facet <- TRUE
  }
  colors <- .np_discrete_palette(length(lev))
  g <- g+ggplot2::scale_colour_manual(values=colors)+
    ggplot2::scale_linetype_manual(values=c("solid","dashed","dotted","dotdash","longdash","twodash","1343","73")[seq_along(lev)])+
    ggplot2::scale_y_continuous(expand=ggplot2::expansion(mult=c(.05,.17)))+
    ggplot2::labs(x=.pub_axis(predictor,predictor_unit),y=.pub_axis(response_name,response_unit),colour=group,linetype=group,subtitle=interval_label,caption=.pub_caption(cap))
  # Add scale/label entries only for aesthetics this plot actually uses;
  # ggplot2 >= 4.0 warns about labels for absent aesthetics.
  if(has_band) g <- g+ggplot2::scale_fill_manual(values=colors)+ggplot2::labs(fill=group)
  if(!is.null(observed)) g <- g+ggplot2::scale_shape_manual(values=c(16,17,15,18,3,4,8,1)[seq_along(lev)])+ggplot2::labs(shape=group)
  if(isTRUE(facet)&&length(lev)>1L) g <- g+ggplot2::facet_wrap(~.g)
  if(is.null(group)) g <- g+ggplot2::guides(colour="none",fill="none",shape="none",linetype="none")
  g+.pub_plot_theme()
}
