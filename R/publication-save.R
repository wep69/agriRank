#' Save an explicit ggplot in publication formats
#' @export
agri_save_plot <- function(plot,file,width=180,height=120,units=c("mm","cm","in"),dpi=300,
                           family="sans",background="white",overwrite=FALSE,save_object=TRUE) {
  units <- match.arg(units)
  if(!inherits(plot,"ggplot")) .agri_stop("Supply an explicit ggplot object.")
  if(!is.character(file)||length(file)!=1L||is.na(file)||!nzchar(file)||!dir.exists(dirname(file))) .agri_stop("Supply a file path in an existing directory.")
  ext <- tolower(tools::file_ext(file)); if(!ext%in%c("pdf","svg","png","tif","tiff")) .agri_stop("Use PDF, SVG, PNG or TIFF.")
  if(!is.numeric(width)||!is.numeric(height)||length(width)!=1L||length(height)!=1L||any(!is.finite(c(width,height))|c(width,height)<=0)) .agri_stop("Positive finite dimensions required.")
  if(!is.numeric(dpi)||length(dpi)!=1L||!is.finite(dpi)||dpi<72||dpi>2400||dpi!=floor(dpi)) .agri_stop("dpi must be an integer from 72 to 2400.")
  inches <- c(width,height)/switch(units,mm=25.4,cm=2.54,in=1)
  if(any(inches>50)||(!ext%in%c("pdf","svg")&&prod(inches*dpi)>1e8)) .agri_stop("Requested dimensions exceed the safety limit.")
  if(!is.character(family)||length(family)!=1L||is.na(family)||!nzchar(family)||!is.character(background)||length(background)!=1L||is.na(background)) .agri_stop("Specify a font family and background colour.")
  if(!is.logical(overwrite)||length(overwrite)!=1L||is.na(overwrite)||!is.logical(save_object)||length(save_object)!=1L||is.na(save_object)) .agri_stop("overwrite and save_object must be logical scalars.")
  files <- c(figure=file); if(save_object) files <- c(files,object=paste0(file,".rds"),metadata=paste0(file,".metadata.csv"))
  if(any(dir.exists(files))||(!overwrite&&any(file.exists(files)))) .agri_stop("Output already exists or is a directory; choose a new path or explicitly allow overwrite.")
  if(ext%in%c("pdf","svg")&&!capabilities("cairo")) .agri_stop("Cairo graphics capability is required for this vector export.")
  dev <- switch(ext,pdf=grDevices::cairo_pdf,svg=grDevices::svg,png="png",tif="tiff",tiff="tiff")
  p <- plot+ggplot2::theme(text=ggplot2::element_text(family=family))
  tmp <- vapply(files,function(f) tempfile(pattern="agri-",tmpdir=dirname(f),fileext=paste0(".",tools::file_ext(f))),character(1))
  on.exit(unlink(tmp),add=TRUE)
  args <- list(filename=unname(tmp["figure"]),plot=p,device=dev,width=width,height=height,units=units,dpi=dpi,bg=background,limitsize=TRUE)
  if(ext%in%c("pdf","svg")) args$family <- family
  if(ext%in%c("tif","tiff")) args$compression <- "lzw"
  do.call(ggplot2::ggsave,args)
  if(save_object) {
    saveRDS(p,tmp["object"])
    utils::write.csv(data.frame(format=ext,width=width,height=height,units=units,dpi=if(ext%in%c("pdf","svg")) NA else dpi,
      family=family,background=background,ggplot2=as.character(utils::packageVersion("ggplot2")),R=R.version.string,
      font_validation="manual verification required; device fallback possible"),tmp["metadata"],row.names=FALSE,fileEncoding="UTF-8")
  }
  if(any(!file.exists(tmp))||any(file.info(tmp)$size<=0)) .agri_stop("Export did not produce all requested files.")
  for(i in seq_along(files)) if(!file.copy(tmp[i],files[i],overwrite=overwrite)) .agri_stop("Unable to copy output: ",files[i])
  invisible(files)
}
