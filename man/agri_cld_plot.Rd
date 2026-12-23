\name{agri_cld_plot}
\alias{agri_cld_plot}
\title{Plot directional letter results}
\usage{agri_cld_plot(x,ylab=NULL)}
\arguments{\item{x}{A factorial or curve CLD result.}\item{ylab}{Optional response label with units.}}
\description{Uses the exact cell letters from the result. Factorial plots show observations, medians and interquartile ranges with third-factor facets. Curve plots show fitted curves and simultaneous curve bands with selected-dose letters based on separate contrast bands. Captions explain the families and limitations. A Unicode-capable graphics device is recommended for Greek.}
\value{A ggplot object.}
\examples{\dontrun{agri_cld_plot(agri_factorial_cld(fit),ylab="Biomass (g)")}}
