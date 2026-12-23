# Weighted PAVA on unique doses, with frequency weights.
.agri_isotonic_ties <- function(x,y) {
 u <- sort(unique(x)); g <- match(x,u); n <- length(u)
 if(n<2L) .agri_stop("Isotonic regression requires at least two distinct doses.")
 w <- tabulate(g,n); m <- vapply(seq_len(n),function(j) mean(y[g==j]),numeric(1))
 lo <- hi <- seq_len(n); j <- 1L; last <- n
 while(j<last) {
   if(m[j]<=m[j+1L]) {j <- j+1L; next}
   m[j] <- (w[j]*m[j]+w[j+1L]*m[j+1L])/(w[j]+w[j+1L]); w[j] <- w[j]+w[j+1L]
   hi[j] <- hi[j+1L]; drop <- j+1L
   m <- m[-drop]; w <- w[-drop]; lo <- lo[-drop]; hi <- hi[-drop]; last <- last-1L; j <- max(1L,j-1L)
 }
 yf <- numeric(n); for(i in seq_len(last)) yf[lo[i]:hi[i]] <- m[i]
 list(x=u,yf=yf)
}
