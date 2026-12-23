.pub_html <- function(z) {
  z <- gsub("&","&amp;",as.character(z),fixed=TRUE)
  z <- gsub("<","&lt;",z,fixed=TRUE); z <- gsub(">","&gt;",z,fixed=TRUE)
  gsub('"',"&quot;",z,fixed=TRUE)
}
.pub_tex <- function(z) {
  map <- stats::setNames(c("\\textbackslash{}","\\{","\\}","\\%","\\&","\\_","\\#","\\$","\\textasciitilde{}","\\textasciicircum{}"," "," "),
                        c("\\","{","}","%","&","_","#","$","~","^","\n","\r"))
  vapply(strsplit(enc2utf8(as.character(z)),"",fixed=TRUE),function(ch) {
    i <- ch %in% names(map); ch[i] <- unname(map[ch[i]]); paste(ch,collapse="")
  },character(1),USE.NAMES=FALSE)
}
#' Export editorial tables with an exact R companion
#' @export
agri_export_table <- function(x,file,overwrite=FALSE) {
  if(!inherits(x,"agri_publication_table")||!is.data.frame(x$raw)||!is.data.frame(x$display)||!is.list(x$metadata)) .agri_stop("A publication table is required.")
  if(!is.character(file)||length(file)!=1L||is.na(file)||!nzchar(file)||!dir.exists(dirname(file))||!is.logical(overwrite)||length(overwrite)!=1L||is.na(overwrite)) .agri_stop("Supply a file path in an existing directory and a logical overwrite flag.")
  ext <- tolower(tools::file_ext(file)); if(!ext%in%c("csv","html","tex","xlsx","docx")) .agri_stop("Supported extensions: csv, html, tex, xlsx, docx.")
  if(ext=="xlsx") .require_pkg("openxlsx","Excel export")
  if(ext=="docx") { .require_pkg("officer","Word export"); .require_pkg("flextable","Word export") }
  d <- x$display; m <- x$metadata; hdr <- unname(m$column_labels[names(d)])
  if(length(hdr)!=ncol(d)||anyNA(hdr)||!ncol(d)||!nrow(d)) .agri_stop("Missing display rows or column labels.")
  stem <- tools::file_path_sans_ext(file)
  paths <- c(main=file,object=paste0(stem,".rds"))
  if(ext=="csv") paths <- c(paths,display=paste0(stem,"_display.csv"),notes=paste0(stem,"_notes.txt"))
  if(anyDuplicated(paths)||any(dir.exists(paths))||(!overwrite&&any(file.exists(paths)))) .agri_stop("An output or companion already exists; choose another name or enable overwrite.")
  tmp <- tempfile("agri-export-",tmpdir=dirname(file)); if(!dir.create(tmp)) .agri_stop("Cannot create temporary export directory.")
  on.exit(unlink(tmp,recursive=TRUE),add=TRUE)
  local <- stats::setNames(file.path(tmp,basename(paths)),names(paths))
  notes <- c(m$caption,m$notes,"Exact raw results, display and metadata: see companion RDS.")
  if(ext=="csv") {
    utils::write.csv(x$raw,local['main'],row.names=FALSE,fileEncoding="UTF-8",na="NA")
    names(d) <- hdr; utils::write.csv(d,local['display'],row.names=FALSE,fileEncoding="UTF-8",na="NA")
    writeLines(enc2utf8(notes),local['notes'],useBytes=TRUE)
  } else if(ext=="html") {
    html_row <- function(i) paste0("<tr>",paste0("<td>",.pub_html(unlist(d[i,,drop=FALSE],use.names=FALSE)),"</td>",collapse=""),"</tr>")
    h <- c('<!doctype html><html lang="en"><head><meta charset="utf-8"><title>agriRank</title>',
      '<style>body{font:16px system-ui,sans-serif;margin:2rem;color:#222}table{border-collapse:collapse;max-width:100%}caption{text-align:left;font-weight:bold;margin-bottom:.7em}th,td{padding:.4em .7em;text-align:left;border-bottom:1px solid #ddd}thead{border-top:2px solid #333;border-bottom:2px solid #333}tbody{border-bottom:2px solid #333}p{max-width:80ch}</style></head><body><table>',
      paste0("<caption>",.pub_html(m$caption),"</caption><thead><tr>",paste0("<th scope=\"col\">",.pub_html(hdr),"</th>",collapse=""),"</tr></thead><tbody>"),
      vapply(seq_len(nrow(d)),html_row,character(1)),"</tbody></table>",paste0("<p>",.pub_html(notes[-1L]),"</p>"),"</body></html>")
    writeLines(enc2utf8(h),local['main'],useBytes=TRUE)
  } else if(ext=="tex") {
    tex_row <- function(z) paste0(paste(.pub_tex(z),collapse=" & ")," \\\\")
    h <- c("% UTF-8 fragment; use XeLaTeX or LuaLaTeX with a Greek-capable font.","\\begin{table}[htbp]","\\centering",paste0("\\caption{",.pub_tex(m$caption),"}"),
      paste0("\\begin{tabular}{",paste(rep("l",ncol(d)),collapse=""),"}"),"\\hline",tex_row(hdr),"\\hline",
      vapply(seq_len(nrow(d)),function(i) tex_row(unlist(d[i,,drop=FALSE],use.names=FALSE)),character(1)),"\\hline","\\end{tabular}","\\par\\smallskip",paste0("\\par\\small ",.pub_tex(notes[-1L])),"\\end{table}")
    writeLines(enc2utf8(h),local['main'],useBytes=TRUE)
  } else if(ext=="xlsx") {
    names(d) <- hdr
    openxlsx::write.xlsx(list(Raw=x$raw,Display=d,Notes=data.frame(note=notes)),file=local['main'],overwrite=TRUE)
  } else {
    doc <- officer::read_docx(); doc <- officer::body_add_par(doc,m$caption,style="Normal")
    ft <- flextable::flextable(d); ft <- flextable::set_header_labels(ft,values=stats::setNames(as.list(hdr),names(d)))
    ft <- flextable::autofit(flextable::theme_booktabs(ft)); doc <- flextable::body_add_flextable(doc,ft)
    for(note in notes[-1L]) doc <- officer::body_add_par(doc,note,style="Normal")
    print(doc,target=local['main'])
  }
  saveRDS(x,local['object'])
  if(!all(file.exists(local))) .agri_stop("An export companion was not created.")
  # Stage all outputs before publishing; file.copy may still fail at filesystem level.
  if(!all(file.copy(local,paths,overwrite=overwrite))) .agri_stop("Could not publish all export files; inspect output directory.")
  invisible(paths)
}
