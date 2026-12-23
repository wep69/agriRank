#' Factorial display from a previously computed directional CLD
#' @export
agri_factorial_plot <- function(x,response_unit=NULL,letters=c("all","first","second","third","none"),connect=FALSE) {
  letters <- match.arg(letters)
  if(!inherits(x,"agri_factorial_cld")) .agri_stop("A stored agri_factorial_cld is required.")
  vars <- x$factors; t <- x$table; raw <- x$observed
  if(!length(vars)%in%c(2L,3L)||anyDuplicated(t$cell)||anyNA(t$cell)) .agri_stop("Invalid factorial cells.")
  .pub_check_frame(t,c(vars,"cell","median","q1","q3","letters_combined")); .pub_check_frame(raw,c("cell","value"))
  idx <- match(raw$cell,t$cell)
  if(anyNA(idx)||!setequal(raw$cell,t$cell)||any(!is.finite(c(raw$value,t$median,t$q1,t$q3)))||any(t$q1>t$median|t$median>t$q3)) .agri_stop("Observed and summary cells cannot be aligned.")
  if(letters=="third"&&length(vars)!=3L) .agri_stop("Third alphabet requires three factors.")
  a <- unique(as.character(t[[vars[1L]]])); b <- unique(as.character(t[[vars[2L]]]))
  if(length(b)>8L) .agri_stop("Use separate panels or fewer than nine second-factor levels for legible shapes.")
  t$.g <- factor(t[[vars[2L]]],levels=b); t$.facet <- if(length(vars)==3L) factor(t[[vars[3L]]],levels=unique(t[[vars[3L]]])) else factor("all")
  # Explicit offsets align summaries, raw data and letters even with irregular group sizes.
  step <- .72/length(b); t$.x <- match(t[[vars[1L]]],a)+(as.integer(t$.g)-(length(b)+1)/2)*step
  raw$.x <- t$.x[idx]; raw$.g <- t$.g[idx]; raw$.facet <- t$.facet[idx]
  pad <- max(diff(range(raw$value))*.045,max(abs(raw$value))*.008,1e-6)
  t$.y <- vapply(t$cell,function(z) max(raw$value[raw$cell==z]),numeric(1))+pad
  t$.lab <- switch(letters,all=t$letters_combined,first=t$letter_1,second=t$letter_2,third=t$letter_3,none=rep("",nrow(t)))
  g <- ggplot2::ggplot(t,ggplot2::aes(x=.x,colour=.g,shape=.g,group=.g))+
    ggplot2::geom_point(data=raw,ggplot2::aes(y=value),position=ggplot2::position_jitter(width=step*.20,height=0,seed=1),alpha=.45,size=1.5)
  if(isTRUE(connect)) g <- g+ggplot2::geom_line(ggplot2::aes(y=median,linetype=.g),linewidth=.45)
  g <- g+ggplot2::geom_pointrange(ggplot2::aes(y=median,ymin=q1,ymax=q3),linewidth=.5,size=.45)+
    ggplot2::scale_x_continuous(breaks=seq_along(a),labels=a)+ggplot2::scale_colour_manual(values=.np_discrete_palette(length(b)))+
    ggplot2::scale_shape_manual(values=c(16,17,15,18,3,4,8,1)[seq_along(b)])+
    ggplot2::scale_y_continuous(expand=ggplot2::expansion(mult=c(.05,.24)))+
    ggplot2::labs(x=vars[1L],y=.pub_axis(x$response,response_unit),colour=vars[2L],shape=vars[2L],caption=.pub_caption(paste("Median and interquartile range; observed points.",x$caption)))
  # Only map the linetype scale/label when connect = TRUE actually draws it;
  # ggplot2 >= 4.0 warns about labels for aesthetics the plot never uses.
  if(isTRUE(connect)) g <- g+
    ggplot2::scale_linetype_manual(values=c("solid","dashed","dotted","dotdash","longdash","twodash","1343","73")[seq_along(b)])+
    ggplot2::labs(linetype=vars[2L])
  if(letters!="none") g <- g+ggplot2::geom_text(ggplot2::aes(y=.y,label=.lab),colour="black",vjust=0,size=3,show.legend=FALSE)
  if(length(vars)==3L) g <- g+ggplot2::facet_wrap(~.facet,labeller=ggplot2::as_labeller(function(z) paste0(vars[3L]," = ",z)))
  g+.pub_plot_theme()
}
