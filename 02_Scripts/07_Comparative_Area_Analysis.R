
# ============================================================
# 07_Comparative_Area_Analysis.R
# Comparative Spatial Area Analysis - 2020
# ============================================================

source("02_Scripts/01_Setup.R")

# 1. Load study area
study_area <- sf::st_read(
  "01_Data/01_Raw/Study_Area.shp",
  quiet = TRUE
)

# 2. Load raster datasets
flood <- terra::rast(
  "01_Data/02_Processed/Flood_Extent_2020.tif"
)

vegetation <- terra::rast(
  "01_Data/02_Processed/Agriculture_Map_2020.tif"
)

overlap <- terra::rast(
  "01_Data/02_Processed/potential_flood_vegetation_overlap_2020.tif"
)

# 3. Function to calculate classified area in hectares
calculate_area <- function(raster, region) {

  region_v <- terra::vect(region)

  region_v <- terra::project(
    region_v,
    terra::crs(raster)
  )

  r <- terra::crop(raster, region_v)
  r <- terra::mask(r, region_v)

  cell_area <- terra::cellSize(
    r,
    unit = "ha"
  )

  classified_area <- terra::ifel(
    r > 0,
    cell_area,
    NA
  )

  result <- terra::global(
    classified_area,
    "sum",
    na.rm = TRUE
  )[1, 1]

  return(as.numeric(result))
}

# 4. Calculate areas for each locality
localities <- c("Aj Jabalain", "Um Rimta")

results <- lapply(localities, function(locality) {

  region <- study_area[
    study_area$adm2_nm == locality,
  ]

  flood_ha <- calculate_area(flood, region)

  vegetation_ha <- calculate_area(
    vegetation, region
  )

  overlap_ha <- calculate_area(overlap, region)

  data.frame(
    Locality = locality,
    Flood_Area_ha = flood_ha,
    Vegetation_Area_ha = vegetation_ha,
    Overlap_Area_ha = overlap_ha,
    Overlap_Percentage = ifelse(
      vegetation_ha > 0,
      100 * overlap_ha / vegetation_ha,
      NA_real_
    )
  )
})

# 5. Combine results
area_comparison <- do.call(rbind, results)

area_comparison[, 2:4] <- round(
  area_comparison[, 2:4], 3
)

area_comparison$Overlap_Percentage <- round(
  area_comparison$Overlap_Percentage, 2
)

print(area_comparison)

# 6. Export results
write.csv(
  area_comparison,
  "03_Outputs/02_Tables/Area_Comparison_2020.csv",
  row.names = FALSE
)

cat("Comparative area analysis completed.\n")
