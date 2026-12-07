# 04_01 - R packages setup
packages <- c(
  'sf', 'terra', 'tidyverse', 'ggplot2',
  'janitor', 'tmap', 'leaflet', 'shiny', 'bslib', 'DT'
)
new_packages <- packages[!packages %in% rownames(installed.packages())]
if (length(new_packages)) install.packages(new_packages)
invisible(lapply(packages, library, character.only = TRUE))
