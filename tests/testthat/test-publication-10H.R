test_that("publication export validates explicit size and destination", {
 p <- agri_distribution_plot(iris,"Sepal.Length","Species")
 expect_error(agri_save_plot(p,tempfile(fileext=".jpg")),"PDF")
 expect_error(agri_save_plot(p,tempfile(fileext=".png"),dpi=0),"dpi")
 expect_error(agri_save_plot(p,tempfile(fileext=".png"),width=100,units="in"),"safety")
})
test_that("PNG export preserves an editable companion and refuses overwrite", {
 skip_if_not(capabilities("png"))
 p <- agri_distribution_plot(iris,"Sepal.Length","Species")
 f <- tempfile(fileext=".png"); files <- agri_save_plot(p,f,width=80,height=70,dpi=100)
 on.exit(unlink(files),add=TRUE)
 expect_true(all(file.exists(files))); expect_s3_class(readRDS(files["object"]),"ggplot")
 expect_error(agri_save_plot(p,f),"already exists")
})
