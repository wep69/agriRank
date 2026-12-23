# Save publication figures

Uses ggplot2 graphic export with explicit physical dimensions. PDF and
SVG use Cairo; raster formats use available ggplot2 devices. TIFF
requests LZW compression. Font embedding and glyph coverage are not
certified. Exports are staged before copying; copying several files is
not atomic.

## Usage

``` r
agri_save_plot(plot, file, width = 180, height = 120,
  units = c("mm", "cm", "in"), dpi = 300, family = "sans",
  background = "white", overwrite = FALSE, save_object = TRUE)
```

## Arguments

- plot:

  Explicit ggplot object.

- file:

  Existing-directory destination ending in pdf, svg, png, tif or tiff.

- width:

  Positive width.

- height:

  Positive height.

- units:

  Physical dimensions in mm, cm or inches.

- dpi:

  Raster resolution, integer from 72 to 2400.

- family:

  Requested font family; glyph coverage must be verified on the target
  system.

- background:

  Background colour.

- overwrite:

  Allow replacement of existing output files.

- save_object:

  Save an editable RDS and CSV export metadata alongside the figure.

## Value

A named character vector of written files.

## Examples

``` r
p <- agri_distribution_plot(iris,"Sepal.Length","Species")
if (FALSE) { # \dontrun{
agri_save_plot(p,tempfile(fileext=".png"),dpi=300)
agri_save_plot(p,tempfile(fileext=".tiff"),dpi=600)
if(capabilities("cairo")) agri_save_plot(p,tempfile(fileext=".pdf"))
} # }
```
