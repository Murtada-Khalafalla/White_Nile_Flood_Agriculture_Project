
# ============================================================
# 09_Area_Validation.R
# Spatial Area Validation - 2020
# ============================================================

source("02_Scripts/01_Setup.R")

library(terra)
library(sf)
library(dplyr)

# 1. Load study areas
study_area <- st_read(
  "01_Data/01_Raw/Study_Area.shp",
  quiet = TRUE
)

# 2. Load raster layers
flood <- rast(
  "01_Data/02_Processed/flood_extent_2020.tif"
)

vegetation <- rast(
  "01_Data/02_Processed/agriculture_map_2020.tif"
)

overlap <- rast(
  "01_Data/02_Processed/potential_flood_vegetation_overlap_2020.tif"
)

# 3. Check raster geometry
cat("\n--- RASTER GEOMETRY ---\n")

print(compareGeom(
  flood, vegetation, overlap,
  stopOnError = FALSE
))

cat("\n--- RASTER CRS ---\n")
print(crs(flood))

# 4. Function to calculate area in hectares
calculate_area <- function(raster, polygon) {

  v <- vect(polygon)

  r <- crop(raster, v)
  r <- mask(r, v)

  pixel_area <- cellSize(r, unit = "ha")

  selected_area <- ifel(
    r > 0,
    pixel_area,
    NA
  )

  result <- global(
    selected_area,
    "sum",
    na.rm = TRUE
  )[1, 1]

  return(as.numeric(result))
}

# 5. Validate each locality
localities <- c(
  "Aj Jabalain",
  "Um Rimta"
)

validation_results <- lapply(
  localities,
  function(locality) {

    polygon <- study_area[
      study_area$adm2_nm == locality,
    ]

    polygon_area <- as.numeric(
      expanse(vect(polygon), unit = "ha")
    )

    data.frame(
      Locality = locality,
      Polygon_Area_ha = polygon_area,
      Flood_Area_ha = calculate_area(flood, polygon),
      Vegetation_Area_ha = calculate_area(vegetation, polygon),
      Overlap_Area_ha = calculate_area(overlap, polygon)
    )
  }
)

validation_results <- bind_rows(validation_results)

# 6. Calculate percentages
validation_results <- validation_results %>%
  mutate(
    Overlap_Flood_Percent =
      100 * Overlap_Area_ha / Flood_Area_ha,

    Overlap_Vegetation_Percent =
      100 * Overlap_Area_ha / Vegetation_Area_ha
  )

# 7. Display results
cat("\n--- VALIDATED AREA RESULTS ---\n")
print(validation_results)

# 8. Export validation table
write.csv(
  validation_results,
  "03_Outputs/02_Tables/Area_Validation_2020.csv",
  row.names = FALSE
)

cat("\nArea validation completed.\n")
