\name{agri_cld_table}
\alias{agri_cld_table}
\title{Format directional letter tables}
\usage{agri_cld_table(x,digits=2L,layout=c("long","wide"),decimal_mark=".")}
\arguments{\item{x}{A factorial or curve CLD result.}\item{digits}{Decimal places.}\item{layout}{Long or wide; wide for categorical factorials only.}\item{decimal_mark}{Period or comma.}}
\description{Formats the original result without recomputing tests. Long tables retain numeric estimates and separate alphabets. Wide tables put the last factor in columns. Caption is stored as an attribute.}
\value{A data frame with caption attribute.}
\examples{\dontrun{agri_cld_table(agri_factorial_cld(fit),layout="wide")}}
