# 01_Setup.R
# Install and load the packages used in this project.

required_packages <- c(
  "terra", "sf", "tidyverse", "ggplot2", "tmap", "shiny"
)

missing_packages <- setdiff(
  required_packages,
  rownames(installed.packages())
)

if (length(missing_packages) > 0) {
  install.packages(missing_packages, dependencies = TRUE)
}

invisible(lapply(required_packages, library, character.only = TRUE))

message("Setup completed.")
