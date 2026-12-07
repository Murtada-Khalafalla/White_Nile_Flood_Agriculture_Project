
# ============================================================
# 10_Final_Results.R
# Final Spatial Results - White Nile Project (2020)
# ============================================================

source("02_Scripts/01_Setup.R")

library(dplyr)

# 1. Load validated results
validation <- read.csv(
  "03_Outputs/02_Tables/Area_Validation_2020.csv"
)

# 2. Prepare locality results
final_results <- validation %>%
  transmute(
    Locality,
    Study_Area_ha = Polygon_Area_ha,
    Flood_Area_ha,
    Vegetation_Area_ha,
    Overlap_Area_ha,
    Overlap_Flood_Percent =
      100 * Overlap_Area_ha / Flood_Area_ha,
    Overlap_Vegetation_Percent =
      100 * Overlap_Area_ha / Vegetation_Area_ha
  )

# 3. Calculate total results
total_row <- data.frame(
  Locality = "Total",
  Study_Area_ha = sum(final_results$Study_Area_ha),
  Flood_Area_ha = sum(final_results$Flood_Area_ha),
  Vegetation_Area_ha = sum(final_results$Vegetation_Area_ha),
  Overlap_Area_ha = sum(final_results$Overlap_Area_ha)
) %>%
  mutate(
    Overlap_Flood_Percent =
      100 * Overlap_Area_ha / Flood_Area_ha,
    Overlap_Vegetation_Percent =
      100 * Overlap_Area_ha / Vegetation_Area_ha
  )

# 4. Combine results
final_results <- bind_rows(
  final_results,
  total_row
)

# 5. Round numerical values
final_results <- final_results %>%
  mutate(
    across(
      where(is.numeric),
      ~ round(.x, 3)
    )
  )

# 6. Display final table
cat("\nFINAL RESULTS - 2020\n")
print(final_results)

# 7. Create output directory
dir.create(
  "03_Outputs/02_Tables",
  recursive = TRUE,
  showWarnings = FALSE
)

# 8. Export CSV
write.csv(
  final_results,
  "03_Outputs/02_Tables/Final_Results_2020.csv",
  row.names = FALSE
)

# 9. Export Excel
if (!requireNamespace("openxlsx", quietly = TRUE)) {
  install.packages("openxlsx")
}

openxlsx::write.xlsx(
  final_results,
  "03_Outputs/02_Tables/Final_Results_2020.xlsx",
  overwrite = TRUE
)

cat("\nFinal results exported successfully.\n")
