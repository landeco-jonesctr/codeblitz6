library(terra)

# team ALS
R_DRIVE <- "R:/landscape_ecology/codeblitz"
LIDAR_DIR  <- file.path(R_DRIVE, "codeblitz4")                   # yearly lidar metric rasters
setwd(R_DRIVE)
lidar_yrs <- list.files(LIDAR_DIR)

als_rasters <- list()
for(yr in lidar_yrs) {
  fn <- file.path(LIDAR_DIR, yr, paste0(yr, "_metrics.tif"))
  r = rast(fn)
  als_rasters[[yr]] <- r
  print(res(r))
}
lapply[lidar_yrs, function(yr)]
plot(als_rasters[[1]][["zmax"]])
