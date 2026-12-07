
# ============================================================
# 08_Results_Visualization.R
# Final Publication-Ready Figures - 2020
# ============================================================

source("02_Scripts/01_Setup.R")

library(ggplot2)
library(dplyr)
library(tidyr)

# 1. Load data
results <- read.csv(
  "03_Outputs/02_Tables/Area_Comparison_2020.csv"
)

# 2. Prepare data
plot_data <- results %>%
  select(
    Locality,
    Flood_Area_ha,
    Vegetation_Area_ha,
    Overlap_Area_ha
  ) %>%
  pivot_longer(
    cols = -Locality,
    names_to = "Indicator",
    values_to = "Area_ha"
  )

# 3. Locality colors
locality_colors <- c(
  "Aj Jabalain" = "#2878B5",
  "Um Rimta" = "#E07A35"
)

# 4. Output directory
dir.create(
  "03_Outputs/01_Maps",
  recursive = TRUE,
  showWarnings = FALSE
)

# 5. Chart function
create_area_chart <- function(
    indicator,
    chart_title,
    file_name) {

  chart_data <- plot_data %>%
    filter(Indicator == indicator)

  max_value <- max(chart_data$Area_ha, na.rm = TRUE)

  chart_data <- chart_data %>%
    mutate(
      Label_Y = Area_ha + max_value * 0.08,
      Value_Label = format(
        round(Area_ha, 2),
        big.mark = ",",
        nsmall = 2,
        scientific = FALSE
      )
    )

  p <- ggplot(
    chart_data,
    aes(
      x = Locality,
      y = Area_ha,
      fill = Locality
    )
  ) +

    geom_col(
      width = 0.52,
      show.legend = FALSE
    ) +

    geom_text(
      aes(
        y = Label_Y,
        label = Value_Label
      ),
      size = 4.2,
      fontface = "bold",
      vjust = 0
    ) +

    scale_fill_manual(
      values = locality_colors
    ) +

    scale_y_continuous(
      labels = scales::label_comma(),
      breaks = scales::breaks_pretty(n = 5),
      limits = c(0, max_value * 1.22),
      expand = expansion(mult = c(0, 0))
    ) +

    labs(
      title = chart_title,
      subtitle = "Aj Jabalain and Um Rimta | 2020",
      x = NULL,
      y = "Area (hectares)",
      caption = "Data source: Sentinel-1 and Sentinel-2 satellite imagery"
    ) +

    theme_classic(base_size = 12) +

    theme(
      plot.title = element_text(
        size = 14,
        face = "bold",
        hjust = 0.5,
        margin = margin(b = 8)
      ),

      plot.subtitle = element_text(
        size = 11,
        color = "grey35",
        hjust = 0.5,
        margin = margin(b = 15)
      ),

      axis.title.y = element_text(
        size = 11,
        face = "bold"
      ),

      axis.text = element_text(
        size = 10,
        color = "grey20"
      ),

      axis.line = element_line(
        color = "grey35",
        linewidth = 0.4
      ),

      panel.grid.major.y = element_line(
        color = "grey88",
        linewidth = 0.4
      ),

      plot.caption = element_text(
        size = 9,
        color = "grey40",
        hjust = 0.5,
        margin = margin(t = 18)
      ),

      plot.margin = margin(
        t = 20,
        r = 25,
        b = 20,
        l = 20
      )
    ) +

    coord_cartesian(clip = "off")

  print(p)

  ggsave(
    filename = file.path(
      "03_Outputs/01_Maps",
      file_name
    ),
    plot = p,
    width = 10,
    height = 7,
    units = "in",
    dpi = 300,
    bg = "white"
  )
}

# 6. Generate figures

create_area_chart(
  "Flood_Area_ha",
  "Potential Flood Extent",
  "Figure_01_Flood_Area_2020.png"
)

create_area_chart(
  "Vegetation_Area_ha",
  "Potential Vegetation Cover",
  "Figure_02_Vegetation_Area_2020.png"
)

create_area_chart(
  "Overlap_Area_ha",
  "Flood–Vegetation Overlap",
  "Figure_03_Flood_Vegetation_Overlap_2020.png"
)

cat("\nAll final figures exported successfully.\n")
