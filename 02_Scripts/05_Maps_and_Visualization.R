
# ============================================================
# 05_Maps_and_Visualization.R
# White Nile Flood & Agriculture Project
# Potential Flood–Vegetation Overlap | 2020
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

# 3. Crop and mask raster to study area
study_v <- terra::vect(study_area)

study_v <- terra::project(
  study_v,
  terra::crs(overlap)
)

overlap_crop <- terra::crop(overlap, study_v)

overlap_mask <- terra::mask(
  overlap_crop,
  study_v
)

# 4. Extract positive overlap cells as points
overlap_binary <- terra::ifel(
  overlap_mask > 0,
  1,
  NA
)

overlap_points <- terra::as.points(
  overlap_binary,
  na.rm = TRUE
)

overlap_sf <- sf::st_as_sf(overlap_points)

overlap_sf <- sf::st_transform(
  overlap_sf,
  sf::st_crs(study_area)
)

# 5. Create output directory
dir.create(
  "03_Outputs/01_Maps",
  recursive = TRUE,
  showWarnings = FALSE
)

# 6. Function to create individual locality maps
create_locality_map <- function(locality_name) {

  region <- study_area[
    study_area$adm2_nm == locality_name,
  ]

  if (nrow(region) == 0) {
    stop(paste("Locality not found:", locality_name))
  }

  region_points <- sf::st_filter(
    overlap_sf,
    region
  )

  p <- ggplot2::ggplot() +

    ggplot2::geom_sf(
      data = region,
      fill = "grey98",
      color = "red",
      linewidth = 0.8
    ) +

    ggplot2::geom_sf(
      data = region_points,
      color = "gold",
      size = 0.35
    ) +

    ggspatial::annotation_scale(
      location = "bl",
      width_hint = 0.25,
      text_cex = 0.7
    ) +

    ggspatial::annotation_north_arrow(
      location = "tr",
      height = grid::unit(0.7, "cm"),
      width = grid::unit(0.7, "cm"),
      style = ggspatial::north_arrow_minimal
    ) +

    ggplot2::coord_sf(expand = TRUE) +

    ggplot2::labs(
      title = "Potential Flood–Vegetation Overlap",
      subtitle = paste(locality_name, "| 2020"),
      y = "Latitude",
      caption = "Data: Sentinel-1 and Sentinel-2"
    ) +

    ggplot2::theme_minimal(base_size = 11) +

    ggplot2::theme(
      plot.title = ggplot2::element_text(
        size = 14,
        face = "bold",
        hjust = 0.5
      ),

      plot.subtitle = ggplot2::element_text(
        size = 11,
        hjust = 0.5
      ),

      plot.caption = ggplot2::element_text(
        size = 8
      ),

      axis.text.x = ggplot2::element_blank(),
      axis.ticks.x = ggplot2::element_blank(),
      axis.title.x = ggplot2::element_blank(),

      plot.margin = ggplot2::margin(
        15, 15, 15, 15
      )
    )

  # Display map
  print(p)

  # Export map
  file_name <- if (locality_name == "Aj Jabalain") {
    "Aj_Jabalain_Overlap_2020.png"
  } else if (locality_name == "Um Rimta") {
    "Um_Rimta_Overlap_2020.png"
  } else {
    paste0(
      gsub(" ", "_", locality_name),
      "_Overlap_2020.png"
    )
  }

  ggplot2::ggsave(
    filename = file.path(
      "03_Outputs/01_Maps",
      file_name
    ),
    plot = p,
    width = 8,
    height = 8,
    dpi = 300
  )

  cat("Exported:", file_name, "\n")
  cat("Overlap points:", nrow(region_points), "\n")
}

# 7. Generate both maps
create_locality_map("Aj Jabalain")

create_locality_map("Um Rimta")

cat("\nBoth locality maps exported successfully.\n")
