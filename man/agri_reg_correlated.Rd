\name{agri_reg_correlated}
\alias{agri_reg_correlated}
\title{Gaussian regression with temporal or spatial residual correlation}
\usage{agri_reg_correlated(formula,data,
 correlation=c("continuous_ar1","spatial_exponential"),group=NULL,
 coordinates,method=c("REML","ML"))}
\arguments{\item{formula}{Explicit fixed-effects mean model, with named numeric response. Include environment effects explicitly when desired.}\item{data}{Complete data frame.}\item{correlation}{Continuous-time AR1 within subjects, or exponential spatial correlation with nugget.}\item{group}{Subject or independent environment identifier, as a column name. Required for temporal correlation.}\item{coordinates}{One numeric time column or two numeric spatial columns in comparable units.}\item{method}{REML or ML. Compare different fixed-effects models using ML, not REML.}}
\description{Native nlme GLS adapter. Each group has its own independent residual correlation matrix, with common covariance parameters. It does not fit random intercepts or slopes, non-Gaussian outcomes, rank inference, or an explicit bootstrap. Spatial coordinates must be distinct within group and in an appropriate projected metric. Inspect normalized residuals and fitted correlation, and verify the assumed covariance model.}
\value{Native gls fit with an agri_dependence attribute.}
\examples{if(requireNamespace("nlme",quietly=TRUE)) {
 set.seed(2)
 d <- expand.grid(time=0:5,plot=factor(1:8))
 d$y <- 3+d$time+rep(rnorm(8),each=6)+rnorm(nrow(d))
 f <- agri_reg_correlated(y~time,d,group="plot",coordinates="time")
 summary(f)
 d <- expand.grid(x=1:5,z=1:5,site=factor(1:3))
 d$y <- d$x+d$z+as.numeric(d$site)+rnorm(nrow(d))
 agri_reg_correlated(y~x+z+site,d,"spatial_exponential","site",c("x","z"))
}}
