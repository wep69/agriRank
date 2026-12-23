a <- commandArgs(TRUE); root <- a[1]; out <- a[2]
stopifnot(getRversion() >= "4.1.0", file.exists(file.path(root,"DESCRIPTION")))
writeLines(capture.output(sessionInfo()),file.path(out,"sessionInfo.txt"))
print(.libPaths()); print(Sys.which(c("make","gcc","pandoc","xelatex"))); print(capabilities())
# Do not fail here merely because Pandoc/TeX are not in PATH: RStudio/TinyTeX may resolve them later.
