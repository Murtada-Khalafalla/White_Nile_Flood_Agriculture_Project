# 03_Spatial_Analysis.R
# Prepare a simple spatial overlap layer.

source("02_Scripts/01_Setup.R")

processed_dir <- "01_Data/02_Processed"
output_dir <- "03_Outputs/01_Maps"

flood <- terra::rast(file.path(processed_dir, "flood_extent_2020.tif"))
agriculture <- terra::rast(file.path(processed_dir, "agriculture_map_2020.tif"))

# Align grids if required.
if (!terra::compareGeom(flood, agriculture, stopOnError = FALSE)) {
  agriculture <- terra::resample(agriculture, flood, method = "near")
}

# Both input rasters use 0/1 coding in the current GEE workflow.
overlap <- (flood == 1) & (agriculture == 1)
names(overlap) <- "potential_flood_vegetation_overlap"

terra::writeRaster(
  overlap,
  file.path(processed_dir, "potential_flood_vegetation_overlap_2020.tif"),
  overwrite = TRUE
)

cat("Spatial overlap layer created.\n")
