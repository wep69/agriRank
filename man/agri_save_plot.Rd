\name{agri_save_plot}
\alias{agri_save_plot}
\title{Save publication figures}
\usage{
agri_save_plot(plot, file, width = 180, height = 120,
  units = c("mm", "cm", "in"), dpi = 300, family = "sans",
  background = "white", overwrite = FALSE, save_object = TRUE)
}
\arguments{
\item{plot}{Explicit ggplot object.}
\item{file}{Existing-directory destination ending in pdf, svg, png, tif or tiff.}
\item{width}{Positive width.}
\item{height}{Positive height.}
\item{units}{Physical dimensions in mm, cm or inches.}
\item{dpi}{Raster resolution, integer from 72 to 2400.}
\item{family}{Requested font family; glyph coverage must be verified on the target system.}
\item{background}{Background colour.}
\item{overwrite}{Allow replacement of existing output files.}
\item{save_object}{Save an editable RDS and CSV export metadata alongside the figure.}
}
\description{Uses ggplot2 graphic export with explicit physical dimensions. PDF and SVG use Cairo; raster formats use available ggplot2 devices. TIFF requests LZW compression. Font embedding and glyph coverage are not certified. Exports are staged before copying; copying several files is not atomic.}
\value{A named character vector of written files.}
\examples{
p <- agri_distribution_plot(iris,"Sepal.Length","Species")
\dontrun{
agri_save_plot(p,tempfile(fileext=".png"),dpi=300)
agri_save_plot(p,tempfile(fileext=".tiff"),dpi=600)
if(capabilities("cairo")) agri_save_plot(p,tempfile(fileext=".pdf"))
}
}
