# 04_Impact_Analysis.R
# Summarise GEE impact statistics and calculate overlap percentage.

source("02_Scripts/01_Setup.R")

input_file <- "01_Data/02_Processed/impact_statistics_2020.csv"
output_file <- "03_Outputs/02_Tables/impact_summary_2020.csv"

impact <- readr::read_csv(input_file, show_col_types = FALSE)

required_columns <- c("Vegetation_ha", "Flood_ha", "Overlap_ha")
missing_columns <- setdiff(required_columns, names(impact))

if (length(missing_columns) > 0) {
  stop(
    "The impact CSV is missing expected columns: ",
    paste(missing_columns, collapse = ", "),
    ". Check the GEE export column names."
  )
}

impact_summary <- impact |>
  dplyr::mutate(
    Overlap_pct_of_vegetation = dplyr::if_else(
      Vegetation_ha > 0,
      100 * Overlap_ha / Vegetation_ha,
      NA_real_
    )
  )

readr::write_csv(impact_summary, output_file)
print(impact_summary)
cat("Impact summary exported to:", output_file, "\n")
