
# ============================================================
# 06_Area_Quantification.R
# Calculate Potential Flood-Vegetation Overlap Area
# ============================================================

source("02_Scripts/01_Setup.R")

# 1. Load study area
study_area <- sf::st_read(
  "01_Data/01_Raw/Study_Area.shp",
  quiet = TRUE
)

# 2. Load overlap raster
overlap <- terra::rast(
  "01_Data/02_Processed/potential_flood_vegetation_overlap_2020.tif"
)

# 3. Calculate cell area in hectares
cell_area <- terra::cellSize(
  overlap,
  unit = "ha"
)

# 4. Calculate overlap area for each locality
localities <- c("Aj Jabalain", "Um Rimta")

results <- lapply(localities, function(locality) {

  region <- study_area[
    study_area$adm2_nm == locality,
  ]

  region_v <- terra::vect(region)

  region_v <- terra::project(
    region_v,
    terra::crs(overlap)
  )

  # Crop and mask overlap raster
  region_overlap <- terra::crop(overlap, region_v)

  region_overlap <- terra::mask(
    region_overlap,
    region_v
  )

  # Crop and mask cell-area raster
  region_area <- terra::crop(cell_area, region_v)

  region_area <- terra::mask(
    region_area,
    region_v
  )

  # Retain only positive overlap cells
  overlap_area <- terra::ifel(
    region_overlap > 0,
    region_area,
    NA
  )

  # Sum overlap area in hectares
  area_ha <- terra::global(
    overlap_area,
    "sum",
    na.rm = TRUE
  )[1, 1]

  data.frame(
    Locality = locality,
    Overlap_Area_ha = round(area_ha, 3)
  )
})

# 5. Combine results
area_results <- do.call(rbind, results)

print(area_results)

# 6. Export results
dir.create(
  "03_Outputs/02_Tables",
  recursive = TRUE,
  showWarnings = FALSE
)

write.csv(
  area_results,
  "03_Outputs/02_Tables/Overlap_Area_2020.csv",
  row.names = FALSE
)

cat("Area quantification completed.\n")
