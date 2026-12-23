
#' Publication-oriented letter table
#' @export
agri_cld_table <- function(x,digits=2L,layout=c("long","wide"),decimal_mark=".") {
  layout <- match.arg(layout)
  if(!inherits(x,c("agri_factorial_cld","agri_curve_cld"))) .agri_stop("A directional CLD result is required.")
  if(!is.numeric(digits)||length(digits)!=1L||!is.finite(digits)||digits!=floor(digits)||digits<0||digits>10||
    length(decimal_mark)!=1L||!decimal_mark%in%c(".",",")) .agri_stop("Invalid formatting settings.")
  fmt <- function(z) formatC(z,format="f",digits=digits,decimal.mark=decimal_mark)
  t <- x$table
  if(inherits(x,"agri_curve_cld")) {
    if(layout!="long") .agri_stop("Curve letter tables use long layout.")
    t$display <- paste0(fmt(t$fit)," [",fmt(t$lower),"; ",fmt(t$upper),"] ",t$letter)
  } else {
    t$display <- paste0(fmt(t$median)," [",fmt(t$q1),"; ",fmt(t$q3),"] ",t$letters_combined)
    if(layout=="wide") {
      vars <- x$factors; col <- tail(vars,1L); rows <- utils::head(vars,-1L)
      key <- as.character(.interaction_key(t,rows)); lev <- unique(t[[col]])
      ans <- t[!duplicated(key),rows,drop=FALSE]; rk <- key[!duplicated(key)]
      for(g in lev) {
        idx <- which(t[[col]]==g); nm <- paste0(col," = ",g)
        if(nm%in%names(ans)) .agri_stop("Wide table column name collision.")
        ans[[nm]] <- t$display[idx[match(rk,key[idx])]]
      }
      t <- ans
    }
  }
  attr(t,"caption") <- paste(x$caption,if(inherits(x,"agri_curve_cld")) "Display: prediction [simultaneous curve limits]." else "Display: median [Q1; Q3].")
  t
}
#' Publication-oriented directional letter figure
#' @export
agri_cld_plot <- function(x,ylab=NULL) {
  if(inherits(x,"agri_factorial_cld")) {
    t <- x$table; vars <- x$factors; raw <- x$observed; idx <- match(raw$cell,t$cell)
    if(anyNA(idx)) .agri_stop("Cannot align observed data with cells.")
    t$.x <- factor(t[[vars[1L]]],levels=unique(t[[vars[1L]]]))
    t$.g <- factor(t[[vars[2L]]],levels=unique(t[[vars[2L]]]))
    t$.facet <- if(length(vars)==3L) factor(t[[vars[3L]]],levels=unique(t[[vars[3L]]])) else factor("all")
    raw$.x <- t$.x[idx]; raw$.g <- t$.g[idx]; raw$.facet <- t$.facet[idx]
    pad <- max(diff(range(raw$value))*.05,max(abs(raw$value))*.01,1e-6)
    t$.y <- vapply(t$cell,function(c) max(raw$value[raw$cell==c]),numeric(1))+pad
    t$.lab <- t$letters_combined
    g <- ggplot2::ggplot(t,ggplot2::aes(x=.x,colour=.g,group=.g))+
      ggplot2::geom_point(data=raw,ggplot2::aes(y=value),position=ggplot2::position_jitterdodge(jitter.width=.08,dodge.width=.65,seed=1),alpha=.5)+
      ggplot2::geom_pointrange(ggplot2::aes(y=median,ymin=q1,ymax=q3),position=ggplot2::position_dodge(width=.65),linewidth=.5)+
      ggplot2::geom_text(ggplot2::aes(y=.y,label=.lab),position=ggplot2::position_dodge(width=.65),vjust=0,size=3,show.legend=FALSE)+
      ggplot2::scale_y_continuous(expand=ggplot2::expansion(mult=c(.05,.2)))+
      ggplot2::labs(x=vars[1L],y=ylab %||% x$response,colour=vars[2L],caption=paste(strwrap(x$caption,width=100),collapse="\n"))
    if(length(vars)==3L) g <- g+ggplot2::facet_wrap(~.facet,labeller=ggplot2::as_labeller(function(z) paste0(vars[3L]," = ",z)))
  } else if(inherits(x,"agri_curve_cld")) {
    t <- x$curves; t$.x <- t[[x$predictor]]; t$.g <- t[[x$group]]
    lab <- x$table; lab$.x <- lab$dose; lab$.g <- lab$group; lab$.lab <- lab$letter
    g <- ggplot2::ggplot(t,ggplot2::aes(x=.x,y=fit,colour=.g,group=.g))+
      ggplot2::geom_ribbon(ggplot2::aes(ymin=lower,ymax=upper,fill=.g),alpha=.15,colour=NA)+
      ggplot2::geom_line()+ggplot2::geom_point(data=lab)+
      ggplot2::geom_text(data=lab,ggplot2::aes(y=upper,label=.lab),vjust=-.4,show.legend=FALSE)+
      ggplot2::facet_wrap(~.g)+ggplot2::scale_y_continuous(expand=ggplot2::expansion(mult=c(.05,.15)))+
      ggplot2::labs(x=x$predictor,y=ylab %||% "Predicted response",colour=x$group,fill=x$group,caption=paste(strwrap(x$caption,width=100),collapse="\n"))
  } else .agri_stop("A directional CLD result is required.")
  g+ggplot2::theme_minimal(base_size=11)+ggplot2::theme(plot.caption=ggplot2::element_text(hjust=0))
}
