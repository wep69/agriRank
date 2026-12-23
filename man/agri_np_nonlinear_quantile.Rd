\name{agri_np_nonlinear_quantile}
\alias{agri_np_nonlinear_quantile}
\title{Nonlinear conditional quantile regression}
\usage{agri_np_nonlinear_quantile(formula,data,start,tau=.5)}
\arguments{\item{formula}{Nonlinear formula.}\item{data}{Complete independent observations.}\item{start}{Named starting parameters.}\item{tau}{Single quantile.}}
\description{Adapter to quantreg::nlrq. Weights and clustered inference are not implemented. Finite predictions do not certify convergence.}
\value{Native nlrq object; not yet integrated with agri_np_bootstrap.}

\examples{\dontrun{
if (requireNamespace("quantreg", quietly=TRUE)) {
  set.seed(31)
  d <- data.frame(x=rep(1:12,each=8))
  d$y <- 2+8*d$x/(3+d$x)+rnorm(nrow(d),sd=.25)
  agri_np_nonlinear_quantile(y~a+b*x/(c+x),d,c(a=2,b=8,c=3),tau=.5)
  agri_np_nonlinear_quantile(y~a+b*x/(c+x),d,c(a=2,b=8,c=3),tau=.75)
  tryCatch(agri_np_nonlinear_quantile(y~a+b*x/(c+x),d,c(a=2,b=8,c=3),tau=1),
           error=function(e) conditionMessage(e))
}
}}
