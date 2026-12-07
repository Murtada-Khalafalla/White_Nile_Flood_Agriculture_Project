# 02_Import_GEE_Data.R
# Import and validate the GEE exports.

source("02_Scripts/01_Setup.R")

raw_dir <- "01_Data/01_Raw"
processed_dir <- "01_Data/02_Processed"

required_files <- c(
  "Study_Area.shp",
  "Flood_Extent_2020.tif",
  "Agriculture_Map_2020.tif",
  "Impact_Statistics_2020.csv"
)

missing_files <- required_files[
  !file.exists(file.path(raw_dir, required_files))
]

if (length(missing_files) > 0) {
  stop(
    "Missing input file(s) in 01_Data/01_Raw/: ",
    paste(missing_files, collapse = ", "),
    "\nCopy the GEE exports into that folder, then rerun this script."
  )
}

study_area <- sf::st_read(
  file.path(raw_dir, "Study_Area.shp"),
  quiet = TRUE
)

flood <- terra::rast(
  file.path(raw_dir, "Flood_Extent_2020.tif")
)

agriculture <- terra::rast(
  file.path(raw_dir, "Agriculture_Map_2020.tif")
)

impact_statistics <- readr::read_csv(
  file.path(raw_dir, "Impact_Statistics_2020.csv"),
  show_col_types = FALSE
)

# Check spatial compatibility before overlay analysis.
if (!terra::same.crs(flood, agriculture)) {
  agriculture <- terra::project(agriculture, flood)
}

if (!terra::same.crs(flood, study_area)) {
  study_area <- sf::st_transform(
    study_area,
    terra::crs(flood)
  )
}

saveRDS(study_area, file.path(processed_dir, "study_area.rds"))
terra::writeRaster(
  flood, file.path(processed_dir, "flood_extent_2020.tif"),
  overwrite = TRUE
)
terra::writeRaster(
  agriculture, file.path(processed_dir, "agriculture_map_2020.tif"),
  overwrite = TRUE
)
readr::write_csv(
  impact_statistics,
  file.path(processed_dir, "impact_statistics_2020.csv")
)

cat("Import completed.\n")
cat("Study area features:", nrow(study_area), "\n")
cat("Flood raster:", terra::ncol(flood), "x", terra::nrow(flood), "\n")
cat("Agriculture raster:", terra::ncol(agriculture), "x", terra::nrow(agriculture), "\n")
cat("Impact statistics rows:", nrow(impact_statistics), "\n")
