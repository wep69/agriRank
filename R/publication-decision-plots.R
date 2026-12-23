#' Plot finite-grid agronomic and economic decisions
#' @export
agri_decision_plot <- function(x,predictors,units=NULL,utility_unit=NULL,interval_label=NULL) {
  d <- if(is.data.frame(x)) x else x$table
  if(!is.character(predictors)||!length(predictors)||length(predictors)>2L||anyNA(predictors)||anyDuplicated(predictors)||any(predictors%in%c("utility","scenario","candidate","optimal","point_optimal","lower","upper"))) .agri_stop("Supply one or two distinct numeric predictor columns.")
  .pub_check_frame(d,c(predictors,"utility"))
  if(!all(vapply(d[c(predictors,"utility")],is.numeric,logical(1)))||any(!is.finite(as.matrix(d[c(predictors,"utility")])))) .agri_stop("Finite numeric grid and utility required.")
  if(is.null(units)) units <- rep(list(NULL),length(predictors))
  if(length(units)!=length(predictors)) .agri_stop("Supply one unit per predictor.")
  scenario <- if("scenario"%in%names(d)) as.character(d$scenario) else rep("all",nrow(d))
  if(anyNA(scenario)||any(!nzchar(scenario))||anyDuplicated(d[c(predictors,intersect("scenario",names(d)))])) .agri_stop("Duplicate candidates or missing scenarios.")
  opt <- if("point_optimal"%in%names(d)) d$point_optimal else if("optimal"%in%names(d)) d$optimal else rep(FALSE,nrow(d))
  has_candidates <- "candidate"%in%names(d)
  cand <- if(has_candidates) d$candidate else rep(FALSE,nrow(d))
  if(!is.logical(opt)||!is.logical(cand)||anyNA(c(opt,cand))) .agri_stop("Stored decision indicators must be complete logical vectors.")
  status <- ifelse(opt,"Point optimum",ifelse(cand,"Candidate set","Other evaluated point"))
  dd <- data.frame(.x=d[[predictors[1L]]],utility=d$utility,.facet=factor(scenario),.decision=factor(status,levels=c("Other evaluated point","Candidate set","Point optimum")))
  band <- any(c("lower","upper")%in%names(d))
  if(band) {
    .pub_limits(d)
    if(is.null(interval_label)&&is.list(x)&&!is.data.frame(x)&&!is.null(x$level)) interval_label <- paste0(100*x$level,"% stored simultaneous band; exploratory")
    if(is.null(interval_label)&&is.list(x)&&!is.data.frame(x)&&!is.null(x$bootstrap$level)) interval_label <- paste0(100*x$bootstrap$level,"% stored simultaneous band; exploratory")
    if(!is.character(interval_label)||length(interval_label)!=1L||is.na(interval_label)||!nzchar(interval_label)) .agri_stop("Specify the stored interval description.")
    dd$lower <- d$lower; dd$upper <- d$upper
  } else if(!is.null(interval_label)) .agri_stop("No stored interval limits.")
  cap <- "Stored finite-grid decisions; no optimization or interpolation. Candidate sets depend on band validity; ties retained as supplied."
  if(length(predictors)==1L) {
    dd <- dd[order(dd$.facet,dd$.x),,drop=FALSE]
    g <- ggplot2::ggplot(dd,ggplot2::aes(x=.x,y=utility))
    if(band) g <- g+ggplot2::geom_errorbar(ggplot2::aes(ymin=lower,ymax=upper),width=0,alpha=.45)
    g <- g+ggplot2::geom_point(ggplot2::aes(shape=.decision),size=2.4)+ggplot2::labs(y=.pub_axis("Utility",utility_unit))
  } else {
    dd$.y <- d[[predictors[2L]]]
    g <- ggplot2::ggplot(dd,ggplot2::aes(x=.x,y=.y))+ggplot2::geom_point(ggplot2::aes(colour=utility,shape=.decision),size=3)+
      ggplot2::scale_colour_viridis_c(name=.pub_axis("Utility",utility_unit))+ggplot2::labs(y=.pub_axis(predictors[2L],units[[2L]]))
    if(band) cap <- paste(cap,"Limits are not drawn on this map; candidate membership is shown from the stored result.")
  }
  g <- g+ggplot2::scale_shape_manual(values=c("Other evaluated point"=16,"Candidate set"=1,"Point optimum"=8),name="Decision")+
    ggplot2::labs(x=.pub_axis(predictors[1L],units[[1L]]),subtitle=interval_label,caption=.pub_caption(cap))
  if(nlevels(dd$.facet)>1L) g <- g+ggplot2::facet_wrap(~.facet)
  g+.pub_plot_theme()
}
