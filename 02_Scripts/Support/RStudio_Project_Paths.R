# 04_02 - Project paths
# Run from the RStudio project root.
RAW_DIR <- '01_Data/01_Raw'
PROCESSED_DIR <- '01_Data/02_Processed'
BOUNDARY_DIR <- '01_Data/03_Boundaries'
MAP_DIR <- '03_Outputs/01_Maps'
TABLE_DIR <- '03_Outputs/02_Tables'
REPORT_DIR <- '03_Outputs/03_Reports'

dirs <- c(RAW_DIR, PROCESSED_DIR, BOUNDARY_DIR, MAP_DIR, TABLE_DIR, REPORT_DIR)
invisible(lapply(dirs, dir.create, recursive = TRUE, showWarnings = FALSE))
