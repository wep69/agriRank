# Editorial representation only: never use display strings as statistical input.
#' Preserve raw results and create an editorial table
#' @export
agri_publication_table <- function(data, caption="", units=NULL, notes=character(),
                                   digits=2L, decimal_mark=".", p_digits=3L,
                                   p_columns=intersect(c("p_value","p_adjusted","p.value","p_boot","p_asymptotic"),names(data)),
                                   metadata=list()) {
  if(!is.data.frame(data)||anyDuplicated(names(data))||any(!nzchar(names(data)))) .agri_stop("Expected a data frame with unique nonempty column names.")
  valid_digits <- function(z) is.numeric(z)&&length(z)==1L&&is.finite(z)&&z==floor(z)&&z>=0&&z<=10
  if(!valid_digits(digits)||!valid_digits(p_digits)||p_digits<1L||length(decimal_mark)!=1L||is.na(decimal_mark)||!decimal_mark%in%c(".",",")) .agri_stop("Invalid editorial formatting settings.")
  if(!is.character(caption)||length(caption)!=1L||is.na(caption)||!is.character(notes)||anyNA(notes)||!is.list(metadata)) .agri_stop("Invalid caption, notes or metadata.")
  if(!is.null(units)&&(!is.character(units)||is.null(names(units))||anyNA(units)||anyDuplicated(names(units))||!all(names(units)%in%names(data)))) .agri_stop("Units must be a named character vector keyed to existing columns.")
  if(!is.character(p_columns)||anyNA(p_columns)||!all(p_columns%in%names(data))) .agri_stop("Unknown p-value columns.")
  p_floor <- 10^(-p_digits)
  fmt <- function(v,n) formatC(v,format="f",digits=n,decimal.mark=decimal_mark)
  display <- data.frame(row.names=seq_len(nrow(data)))
  for(nm in names(data)) {
    v <- data[[nm]]
    if(!is.atomic(v)||!is.null(dim(v))) .agri_stop("Editorial tables require scalar columns; extract matrix/list columns explicitly.")
    if(nm%in%p_columns) {
      if(!is.numeric(v)||any(!is.na(v)&(!is.finite(v)|v<0|v>1))) .agri_stop("Invalid p-value column: ",nm)
      d <- rep("NA",length(v)); good <- !is.na(v)
      d[good] <- fmt(v[good],p_digits)
      d[good & v>0 & v<p_floor] <- paste0("<",fmt(p_floor,p_digits))
      d[good & v==0] <- "0 (reported)"
    } else if(is.numeric(v)&&!inherits(v,c("Date","POSIXt","difftime"))) {
      d <- rep("NA",length(v)); good <- is.finite(v)
      # Counts are rendered as integers only when they actually are integers.
      is_count <- grepl("^(n$|n_|B$|B_|replicate$|failures$|successful$|warnings$)",nm)&&all(v[good]==floor(v[good]))
      d[good] <- fmt(v[good],if(is_count) 0L else digits)
      d[is.infinite(v)] <- as.character(v[is.infinite(v)])
    } else {
      d <- as.character(v); d[is.na(v)] <- "NA"
    }
    display[[nm]] <- d
  }
  labels <- stats::setNames(names(data),names(data))
  if(length(units)) labels[names(units)] <- paste0(names(units)," (",units,")")
  if(any(vapply(data[p_columns],function(v) any(v==0,na.rm=TRUE),logical(1)))) notes <- c(notes,"A reported zero p-value may reflect numerical precision; it is not evidence of an exact zero probability.")
  structure(list(raw=data,display=display,metadata=c(list(caption=caption,units=units,column_labels=labels,notes=notes,digits=digits,decimal_mark=decimal_mark,p_digits=p_digits,p_columns=p_columns),list(context=metadata))),class="agri_publication_table")
}

#' Descriptive statistics by observed agricultural treatment cells
#' @export
agri_descriptive_table <- function(data,response,by=character(),unit=NULL,response_unit=NULL,
                                   digits=2L,decimal_mark=".") {
  if(!is.data.frame(data)||!is.character(response)||length(response)!=1L||anyNA(response)||!is.character(by)||anyNA(by)||anyDuplicated(by)||!is.character(unit)&&!is.null(unit)) .agri_stop("Invalid response, grouping or unit specification.")
  if(!all(c(response,by,unit)%in%names(data))||response%in%by||anyDuplicated(unit)||!nrow(data)) .agri_stop("Unknown or duplicate variables, or empty data.")
  reserved <- c("n_rows","n_observed","n_nonfinite","n_units_observed","mean","sd","median","q1","q3","min","max")
  if(any(by%in%reserved)||!is.numeric(data[[response]])||!is.null(dim(data[[response]]))) .agri_stop("Numeric scalar response and noncolliding grouping columns required.")
  if(length(c(by,unit))&&anyNA(data[unique(c(by,unit))])) .agri_stop("Missing grouping or experimental-unit identifiers.")
  # Numeric group IDs avoid concatenation collisions in user labels.
  key <- if(length(by)) interaction(lapply(data[by],function(v) factor(match(v,unique(v)))),drop=TRUE,lex.order=TRUE) else factor(rep(1L,nrow(data)))
  rows <- lapply(split(seq_len(nrow(data)),key),function(i) {
    y <- data[[response]][i]; ok <- is.finite(y); z <- y[ok]; n <- length(z)
    q <- if(n) stats::quantile(z,c(.25,.5,.75),names=FALSE,type=7) else rep(NA_real_,3L)
    ans <- data.frame(n_rows=length(i),n_observed=n,n_nonfinite=sum(!ok),
      n_units_observed=if(length(unit)) nrow(unique(data[i[ok],unit,drop=FALSE])) else NA_integer_,
      mean=if(n) mean(z) else NA_real_,sd=if(n>1L) stats::sd(z) else NA_real_,median=q[2],q1=q[1],q3=q[3],min=if(n) min(z) else NA_real_,max=if(n) max(z) else NA_real_)
    if(length(by)) cbind(data[i[1L],by,drop=FALSE],ans) else ans
  })
  tab <- do.call(rbind,rows); rownames(tab) <- NULL
  measure <- c("mean","sd","median","q1","q3","min","max")
  units <- if(is.null(response_unit)) NULL else stats::setNames(rep(response_unit,length(measure)),measure)
  if(!is.null(response_unit)&&(!is.character(response_unit)||length(response_unit)!=1L||is.na(response_unit))) .agri_stop("Supply one response unit.")
  agri_publication_table(tab,caption=paste("Observed descriptive statistics:",response),units=units,digits=digits,decimal_mark=decimal_mark,
    notes=c("Counts refer to rows; distinct observed units are counted only when identifiers are supplied.","Only observed groups are summarized. Non-finite responses are counted and excluded from summaries. SD is undefined for fewer than two observations; quartiles use type 7."),metadata=list(response=response,by=by,unit=unit,estimand="observed descriptive statistics; not model-adjusted"))
}
