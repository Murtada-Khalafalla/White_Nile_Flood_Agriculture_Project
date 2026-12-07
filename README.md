# White Nile Flood & Agriculture Project

**Study area:** Aj Jabalain and Um Rimta, White Nile State, Sudan  
**Analysis year:** 2020  
**Tools:** Google Earth Engine (GEE), R, RStudio, and R Shiny

## 1. Project overview

This project uses satellite-derived spatial layers and R-based analysis to examine potential flood extent, mapped vegetation, and their spatial overlap in two pilot localities in White Nile State, Sudan. GEE is used for satellite-data preparation and export. R is used for data handling, spatial analysis, area calculations, visualisation, and reporting. An R Shiny dashboard presents the final indicators, maps, and results.

## 2. Project structure

| Folder / file | Purpose |
|---|---|
| `00_README/` | Project guide and methodology checklist. |
| `01_GEE_Scripts/` | GEE scripts for study-area setup and satellite-data availability checks. |
| `02_Event_Selection/` | Flood-event register and event-selection rules. |
| `03_GEE_Exports/` | Register of datasets exported from GEE. |
| `01_Data/01_Raw/` | Raw GEE exports and original input files. |
| `01_Data/02_Processed/` | Processed raster and vector datasets used in analysis. |
| `02_Scripts/` | Main R workflow scripts, numbered in execution order. |
| `02_Scripts/Support/` | Optional RStudio setup and export-check helper scripts. |
| `03_Outputs/01_Maps/` | Maps and figures. |
| `03_Outputs/02_Tables/` | CSV and Excel results. |
| `03_Outputs/03_Reports/` | Report output folder. |
| `04_Dashboard/` | R Shiny application (`app.R`). |
| `White_Nile_Flood_Agriculture_Final_Report_2020.docx` | Final project report. |
| `White_Nile_Flood_Agriculture_Project.Rproj` | RStudio project file. |

Each dataset and output has one canonical location. The previous duplicate placeholder folders (`05_Data`, `06_Outputs`) and the separate `04_RStudio` folder have been removed or consolidated.

## 3. Workflow

1. Review the study area and satellite-data preparation scripts in `01_GEE_Scripts/`.
2. Prepare and export the required spatial layers from GEE.
3. Keep raw input files in `01_Data/01_Raw/` and processed files in `01_Data/02_Processed/`.
4. Open `White_Nile_Flood_Agriculture_Project.Rproj` in RStudio.
5. Run the required R scripts in `02_Scripts/` in numerical order, following the project workflow and available input files.
6. Review maps and tables in `03_Outputs/`.
7. Open `04_Dashboard/app.R` and select **Run App**.

### Main R scripts

- `01_Setup.R` — install and load required R packages.
- `02_Import_GEE_Data.R` — import and check GEE exports.
- `03_Spatial_Analysis.R` — spatial processing and overlay preparation.
- `04_Impact_Analysis.R` — supporting impact-statistics analysis.
- `05_Maps_and_Visualization.R` — map production.
- `06_Area_Quantification.R` — area calculations.
- `07_Comparative_Area_Analysis.R` — locality comparison.
- `08_Results_Visualization.R` — results figures.
- `09_Area_Validation.R` — spatial and area consistency checks.
- `10_Final_Results.R` — final result tables.

Run scripts from the RStudio project root so relative paths resolve correctly. Some scripts are supporting/alternative analysis steps; use the outputs and dependencies described in the scripts rather than assuming every script must be rerun for the already completed dashboard.

## 4. Dashboard

The dashboard is located at `04_Dashboard/app.R`. It includes:

- A locality filter for both localities, Aj Jabalain, or Um Rimta.
- Key indicators for study area, potential flood area, mapped vegetation area, and overlap area.
- Comparative charts.
- Maps for Aj Jabalain and Um Rimta.
- A final results table and CSV download.

The dashboard reads the locality maps from `03_Outputs/01_Maps/`. Install the required packages if needed:

```r
install.packages(c("shiny", "ggplot2"))
```

## 5. Final results (2020)

All area measurements are in hectares (ha).

| Indicator | Aj Jabalain | Um Rimta | Total |
|---|---:|---:|---:|
| Study area | 397,369.000 | 316,852.200 | 714,221.200 |
| Potential flood area | 1,076.666 | 2,899.489 | 3,976.155 |
| Mapped vegetation area | 187,744.100 | 6,262.207 | 194,006.307 |
| Flood–vegetation overlap | 82.558 | 1.309 | 83.867 |

The overall overlap represents approximately **2.109%** of the combined potential flood area and **0.043%** of the combined mapped vegetation area. Overall percentages are calculated from combined area totals, not by averaging locality percentages.

## 6. Interpretation and limitations

- Use the term **potential flood area**. The mapped layer is satellite-derived and exploratory; it is not independently validated evidence of confirmed flood extent.
- The vegetation layer represents mapped vegetation from the project's satellite-derived workflow. It is **not** a verified agricultural-land classification.
- Flood–vegetation overlap is a spatial intersection between two mapped layers. It does **not** measure crop loss, prove flood damage, or establish that agricultural production was affected.
- Spatial consistency checks do not establish thematic classification accuracy.
- Results should be interpreted as preliminary spatial indicators for the selected localities and analysis year.

## 7. Key outputs

Maps and figures are stored in `03_Outputs/01_Maps/`, including:

- `Figure_01_Flood_Area_2020.png`
- `Figure_02_Vegetation_Area_2020.png`
- `Figure_03_Flood_Vegetation_Overlap_2020.png`
- `Aj_Jabalain_Overlap_2020.png`
- `Um_Rimta_Overlap_2020.png`

Tables are stored in `03_Outputs/02_Tables/`. The final report is provided in the project root as `White_Nile_Flood_Agriculture_Final_Report_2020.docx`.

## 8. Reproducibility

Keep all Shapefile sidecar files (`.shp`, `.shx`, `.dbf`, `.prj`, etc.) together in the same folder. Do not rename input files unless the corresponding paths in the R scripts are updated. Record changes to thresholds, dates, or processing settings before regenerating outputs.
