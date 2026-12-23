\name{agri_np_dose_growth}
\alias{agri_np_dose_growth}
\alias{predict.agri_np_dose_growth}
\title{Increasing dose-response and growth curves}
\usage{agri_np_dose_growth(formula,data,model=c("mitscherlich","emax",
 "log_logistic","logistic","gompertz","richards"),weights=NULL,B=0L,
 level=.95,seed=1,min_valid=.8,n=100L)
\method{predict}{agri_np_dose_growth}(object,newdata=NULL,...)}
\arguments{\item{formula}{Simple response ~ predictor formula.}\item{data}{Independent plots with finite numeric values.}\item{model}{Increasing mean-response model.}\item{weights}{Positive row weights.}\item{B}{Zero or bootstrap replicate count.}\item{level}{Interval level.}\item{seed}{Random seed.}\item{min_valid}{Minimum valid fraction.}\item{n}{Prediction grid size.}\item{object}{Fitted object.}\item{newdata}{Numeric values within observed range.}\item{...}{Reserved.}}
\description{Weighted least squares with multistart bounded nonlinear profile optimization. Mitscherlich, Emax and log-logistic require nonnegative doses. Logistic, Gompertz and Richards permit centered time. For Richards, location is a shape-dependent location parameter, not necessarily the inflection. Rate and ED50 are returned on the original predictor scale. Numerical convergence does not guarantee parameter identification; inspect boundaries, design support and asymptote plausibility. Bootstrap is exploratory, stratified by observed dose/time with at least two independent plots per level; no blocked or longitudinal inference.}
\value{List with parameters, curves, observed values, fitted values, numerical profile and optional bootstrap ledger.}
\references{Ritz et al. (2015). Dose-Response Analysis Using R. \doi{10.1371/journal.pone.0146021}.}
\examples{d <- data.frame(x=rep(0:7,each=3))
 d$y <- 2+8*(1-exp(-.4*d$x))
 f <- agri_np_dose_growth(y~x,d)
 predict(f,c(1,3,5))
 d$y <- 3+12*d$x/(2+d$x)
 agri_np_dose_growth(y~x,d,model="emax")
 d$y <- 1+10*plogis(d$x-3)
 agri_np_dose_growth(y~x,d,model="logistic")}
