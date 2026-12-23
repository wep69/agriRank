\name{agri_dose_decision}
\alias{agri_dose_decision}
\title{Finite-grid agronomic and economic decisions for nonlinear dose fits}
\usage{agri_dose_decision(object,doses=NULL,price_ratios=c(agronomic=0),n=201L)}
\arguments{\item{object}{Fitted plateau or dose-growth object.}\item{doses}{Optional feasible candidate dose vector.}\item{price_ratios}{Nonnegative input/output price ratios, optionally named by scenario.}\item{n}{Default grid size.}}
\description{For every price scenario, directly evaluates predicted response minus cost on a finite feasible grid inside observed support. Zero price ratio gives the agronomic decision. All ties are retained, including plateau points. These are point decisions conditional on the fitted model and fixed prices, not confidence intervals or global continuous optima.}
\value{Full decision table, all optimum rows and support.}
\examples{d <- data.frame(x=rep(0:7,each=3)); d$y <- 2+3*pmin(d$x,4)
 f <- agri_np_plateau(y~x,d)
 agri_dose_decision(f,0:7)
 agri_dose_decision(f,0:7,c(low=.5,high=4))
 agri_dose_decision(f,seq(0,7,.5),c(agronomic=0,market=1))}
