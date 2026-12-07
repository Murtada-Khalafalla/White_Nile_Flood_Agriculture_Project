# Complete Guide to the White Nile Flood & Agriculture Project

**A practical reference to the project structure, Google Earth Engine, RStudio, outputs, results, and the R Shiny Dashboard**  
**Study areas:** Aj Jabalain and Um Rimta, White Nile State, Sudan  
**Results year:** 2020

---

## 1. Project Overview

This project conducts an exploratory spatial analysis of the relationship between **Potential Flood Area** and **Mapped Vegetation Area** in Aj Jabalain and Um Rimta. It calculates the spatial intersection of the two raster layers, compares the results between the two localities, and presents the findings through maps, tables, charts, a report, and an interactive dashboard.

The workflow separates the roles of the three main tools:

1. **Google Earth Engine (GEE):** explore satellite data, prepare spatial layers, and export data.
2. **R / RStudio:** import and inspect data, perform spatial analysis, calculate areas, and produce tables and charts.
3. **R Shiny:** present the final results in an interactive interface.

The project does not use `rgee` and does not depend on Python. GEE scripts are written in JavaScript and remain separate from the R scripts.

> **Interpretation limits:** The current results refer to 2020. The flood layer represents potential inundation derived from satellite data; it is not independent proof that a flood occurred. The vegetation layer is not a validated agricultural-land classification. Therefore, spatial overlap between the two layers does not establish crop damage or agricultural losses.

## 2. End-to-End Workflow

```text
Study-area boundaries
       |
       v
Google Earth Engine (JavaScript)
  - Check Sentinel-1 availability
  - Check Sentinel-2 availability
  - Check CHIRPS availability
  - Display SRTM and JRC as supporting spatial context
  - Prepare/export the required layers
       |
       v
01_Data/01_Raw
  - Study_Area shapefile
  - Flood_Extent_2020.tif
  - Agriculture_Map_2020.tif
  - Impact_Statistics_2020.csv
       |
       v
RStudio: import, inspection, and processing
       |
       v
Create the Flood AND Vegetation overlap layer
       |
       v
Calculate areas and percentages; perform spatial checks
       |
       v
03_Outputs: maps + tables + report
       |
       v
04_Dashboard/app.R: Shiny dashboard
```

## 3. Main Project Folder Structure

| Folder/file | Purpose |
|---|---|
| `00_README/` | Project guides and the methodological checklist. |
| `01_GEE_Scripts/` | JavaScript files used in GEE. |
| `01_Data/01_Raw/` | Original input data used by the R workflow. |
| `01_Data/02_Processed/` | Data copies prepared in R, including the overlap layer. |
| `02_Event_Selection/` | Register and rules for selecting historical flood seasons; this stage is not yet complete. |
| `02_Scripts/` | Main R analysis scripts. |
| `02_Scripts/Support/` | Helper files for RStudio setup, file checks, and paths. |
| `03_GEE_Exports/` | Register documenting GEE exports; it is not a substitute for the data files themselves. |
| `03_Outputs/01_Maps/` | Maps and charts in PNG format. |
| `03_Outputs/02_Tables/` | CSV and Excel tables. |
| `03_Outputs/03_Reports/` | Folder reserved for reports; it may be empty if the report is stored in the project root. |
| `04_Dashboard/` | R Shiny application in `app.R`. |
| `README.md` | Short project description and instructions for opening it. |
| `White_Nile_Flood_Agriculture_Final_Report_2020.docx` | Final project report. |
| `White_Nile_Flood_Agriculture_Project.Rproj` | RStudio project file, used to open the project and set the working directory. |

---

# Part I: Google Earth Engine (GEE)

## 4. The Role of GEE in This Project

Google Earth Engine is used to access satellite image collections and cloud-hosted geospatial datasets, filter imagery by study area and time period, prepare the required layers, and export them. These tasks are performed in the **GEE Code Editor** using JavaScript.

### 4.1 Data Sources Referenced in the Project

| Source | Intended use | Interpretive note |
|---|---|---|
| Sentinel-1 GRD | Radar data to support water/inundation detection | Radar response is affected by surface characteristics, moisture, and land cover. The availability of an image alone does not prove flooding. |
| Sentinel-2 SR Harmonized | Optical data for land-cover and vegetation analysis | The vegetation index or classification rules must be specified and validated before describing the output as agriculture. |
| CHIRPS Daily | Daily rainfall context | Supporting data for understanding rainfall conditions; it is not, by itself, a flood map. |
| SRTM | Elevation, terrain, and slope derivation | Supporting topographic context. |
| JRC Global Surface Water | Historical surface-water occurrence | A supporting reference for distinguishing usual water presence from potentially unusual water appearance. |
| UNOSAT or local records | Potential independent reference for validating inundation events | Event-selection rules mention these sources where available; the current project files do not contain a complete independent validation dataset. |

### 4.2 Explanation of the GEE Files Actually Included

Folder: `01_GEE_Scripts/`

#### `01_01_Study_Area_Setup.js`
- Requires the validated study-area boundary to be imported into GEE as an Asset.
- The imported variable must be named `studyArea` before running the script.
- Displays the study-area boundary and prints the feature count, a sample feature, and its geometry.
- A comment in the script warns against drawing approximate boundaries for final analysis.

#### `01_02_Sentinel1_Availability.js`
- Checks the `COPERNICUS/S1_GRD` collection.
- Restricts the collection to the study area using `filterBounds(studyArea)`.
- Checks the period from 1 January 2019 to 1 January 2025.
- Filters for IW acquisition mode and the presence of the VV band.
- Prints the image count and some of the first images.
- **This is an availability-check script.** In its current form, it does not perform final flood classification or export a Flood Extent map.

#### `01_03_Sentinel2_Availability.js`
- Checks the `COPERNICUS/S2_SR_HARMONIZED` collection.
- Filters images by the study-area boundary and the 2019–2024 period.
- Prints the image count and a sample of images.
- **This is an availability-check script.** In its current form, it does not classify vegetation or export a final vegetation map.

#### `01_04_CHIRPS_Availability.js`
- Checks the `UCSB-CHG/CHIRPS/DAILY` collection over the same period.
- Prints the rainfall-image count and some of the first images.
- In its current form, it does not calculate rainfall totals or export a rainfall time series or map.

#### `01_05_Terrain_and_Permanent_Water.js`
- Loads SRTM from `USGS/SRTMGL1_003` and clips it to the study area.
- Derives slope using `ee.Terrain.slope`.
- Loads `JRC/GSW1_4/GlobalSurfaceWater` and selects the `occurrence` band.
- Displays elevation, slope, and water occurrence on the map.
- In its current form, it does not contain export commands for these layers.

### 4.3 How to Run the GEE Files

1. Open the GEE Code Editor.
2. Import the validated study-area boundary into the Assets section.
3. Confirm that the imported variable is named `studyArea`.
4. Open the files in `01_GEE_Scripts/` in numerical order.
5. Run the study-area setup script first.
6. Run the Sentinel-1, Sentinel-2, and CHIRPS availability-check scripts.
7. Run the terrain and permanent-water script.
8. Review the image counts and displayed layers, and record any observations.

**Important:** The five GEE scripts currently included are setup, availability-check, and supporting geographic-context scripts. The final data layers used in R are already present in `01_Data/01_Raw/`, but the classification and export scripts that produced those files are not included among the five current GEE scripts. Do not assume that running these five scripts will automatically recreate the final GeoTIFF files.

## 5. Flood Event Selection Register

Folder: `02_Event_Selection/`

### `02_01_Flood_Event_Register.csv`
This register is intended to document each candidate flood season or event. Its fields include:
- `event_id`: event identifier.
- `season_year`: season year.
- `pre_start` and `pre_end`: pre-event period.
- `during_start` and `during_end`: event period.
- `post_start` and `post_end`: post-event period.
- `reference_source`: independent reference source.
- `selection_status`: event-selection status.
- `notes`: notes.

The current register contains candidate events with `Pending` status and incomplete dates. It therefore does not represent a completed analysis of three events.

### `02_02_Event_Selection_Rules.md`
This file describes rules for selecting three historical seasons based on Sentinel-1 and Sentinel-2 availability, CHIRPS context, and the availability of an independent reference such as UNOSAT or local records. It also requires pre-event, during-event, and post-event windows to be defined, dates not to be assumed, and a season not to be described as a flood without supporting evidence.

**Current status:** The approved results in this project refer to 2020 only. A separate three-event analysis or multi-event comparison has not yet been completed.

## 6. GEE Export Register

Folder: `03_GEE_Exports/`

The file `03_01_Export_Register.csv` is used to document exported data and its metadata. Use it to record the layer name, source, time period, file type, storage location, and export status. The register documents exports; it does not necessarily contain the spatial data itself.

---

# Part II: Data in RStudio

## 7. Raw Data: `01_Data/01_Raw/`

This folder is the repository for the original inputs used by the R workflow.

| File | Type | Purpose |
|---|---|---|
| `Study_Area.shp` | Shapefile | Administrative boundaries defining the analysis extent. |
| `Study_Area.shx` | Shapefile sidecar | Geometry index required with the other Shapefile components. |
| `Study_Area.dbf` | Shapefile sidecar | Attribute table containing administrative fields. |
| `Study_Area.prj` | Shapefile sidecar | Coordinate reference system information. |
| `Study_Area.cpg` | Shapefile sidecar | Text encoding information for the attribute table. |
| `Flood_Extent_2020.tif` | GeoTIFF | Potential flood/inundation layer for 2020. |
| `Agriculture_Map_2020.tif` | GeoTIFF | Vegetation/classification layer available in the project; it must not be treated as a validated agricultural classification without thematic validation. |
| `Impact_Statistics_2020.csv` | CSV | Supporting area statistics; the analysis code expects the columns `Vegetation_ha`, `Flood_ha`, and `Overlap_ha`. |

Keep all Shapefile sidecar files together in the same folder. Do not move the `.shp` file on its own.

## 8. Processed Data: `01_Data/02_Processed/`

| File | Purpose |
|---|---|
| `study_area.rds` | R version of the study-area boundaries saved using `saveRDS`. |
| `flood_extent_2020.tif` | Flood layer imported and prepared by R. |
| `agriculture_map_2020.tif` | Vegetation/classification layer imported and prepared by R. |
| `impact_statistics_2020.csv` | Copy of the statistics table after reading and saving it again. |
| `potential_flood_vegetation_overlap_2020.tif` | Binary raster representing the spatial intersection of the two layers. |

The difference between Raw and Processed is that Raw preserves the original input data, while Processed stores copies prepared for analysis. Keep the original data; do not replace it with processed copies.

---

# Part III: R Scripts

## 9. R Environment and Packages

Folder: `02_Scripts/`

The project primarily uses the following packages:
- `terra`: reading and processing raster data and calculating areas.
- `sf`: reading and processing boundaries and vector data.
- `tidyverse`: data organization and transformation.
- `ggplot2`: chart production.
- `tmap`: included among the project setup packages.
- `shiny`: running the dashboard.

Some scripts also use functions from `ggspatial`, `scales`, and `openxlsx`. If these packages are not installed in your R environment, you may need to install them before running the relevant script.

### 9.1 `01_Setup.R` — Set Up the R Environment

- Defines the required core packages.
- Checks which packages are installed.
- Installs missing packages.
- Loads packages into the current R session.
- Run this at the beginning of the workflow.

### 9.2 `02_Import_GEE_Data.R` — Import GEE Data

- Runs the setup script first.
- Defines the Raw and Processed folders.
- Checks that the four required input files exist.
- Reads the study-area boundaries using `sf::st_read`.
- Reads the two raster layers using `terra::rast`.
- Reads the statistics table using `readr::read_csv`.
- Checks coordinate reference system (CRS) compatibility; if needed, reprojects the vegetation layer to the flood-layer CRS.
- Saves the data in the Processed folder.

If the script stops because a file is missing, check the file names and locations before continuing. Do not rename files unless you also update the paths in the scripts.

### 9.3 `03_Spatial_Analysis.R` — Spatial Analysis and Overlap Creation

- Reads the flood and vegetation layers from Processed.
- Checks raster geometry alignment; if the grids do not match, resamples the vegetation layer to the flood grid using `near`.
- Creates a binary intersection using the following condition:

```r
overlap <- (flood == 1) & (agriculture == 1)
```

A cell is marked as overlap only when the flood value equals 1 and the vegetation-layer value also equals 1.
- Saves the output as `potential_flood_vegetation_overlap_2020.tif`.

This analysis assumes the 0/1 coding referenced in the script. If the input rasters use different value coding, inspect their values before applying the same condition.

### 9.4 `04_Impact_Analysis.R` — Supporting Statistics Summary

- Reads `impact_statistics_2020.csv` from Processed.
- Checks that the columns `Vegetation_ha`, `Flood_ha`, and `Overlap_ha` exist.
- Calculates overlap as a percentage of vegetation area:

```r
100 * Overlap_ha / Vegetation_ha
```

- Saves a summary to `03_Outputs/02_Tables/impact_summary_2020.csv`.

This script analyzes the supporting statistics table; it does not replace raster-based area calculation.

### 9.5 `05_Maps_and_Visualization.R` — Overlap Maps

- Reads the study-area boundaries and overlap raster.
- Crops the raster to the study-area boundaries and applies the area mask.
- Converts positive overlap cells to points for display over the locality boundaries.
- Creates a separate map for Aj Jabalain and Um Rimta.
- Adds a scale bar, north arrow, title, and data source.
- Saves both maps as PNG files at 300 dpi in `03_Outputs/01_Maps/`.

This script uses `ggspatial` in addition to the core packages. Install it if R reports that the package is missing.

### 9.6 `06_Area_Quantification.R` — Calculate Overlap Area

- Calculates the area of each raster cell using `terra::cellSize(..., unit = "ha")`.
- Crops the overlap raster and cell-area raster to each locality boundary.
- Retains only cells with positive overlap values.
- Sums the areas and exports `Overlap_Area_2020.csv`.

Cell-area calculation is important because the area of a cell in a geographic coordinate system can vary spatially.

### 9.7 `07_Comparative_Area_Analysis.R` — Compare the Two Localities

The purpose of this script is to calculate flood, vegetation, and overlap areas for each locality, then calculate overlap as a percentage of vegetation area.

**Technical warning before rerunning:** The current script requests `Flood_Extent_2020.tif` and `Agriculture_Map_2020.tif` from `01_Data/02_Processed/`, while the actual files in that folder are named `flood_extent_2020.tif` and `agriculture_map_2020.tif` in lowercase. The script may therefore stop because of the file-name mismatch. Align the paths with the actual file names before running it.

### 9.8 `08_Results_Visualization.R` — Charts

- Reads the `Area_Comparison_2020.csv` comparison table.
- Reshapes the indicators into a format suitable for plotting.
- Creates three charts: potential flood area, vegetation area, and overlap area.
- Saves the charts as PNG files at 300 dpi in the maps folder.

### 9.9 `09_Area_Validation.R` — Spatial and Area Consistency Checks

- Reads the boundaries and the flood, vegetation, and overlap layers.
- Checks raster geometry compatibility and prints the CRS.
- Calculates each locality's boundary area and the areas of the raster layers within it.
- Calculates overlap as a percentage of flood area and as a percentage of vegetation area.
- Saves the results to `Area_Validation_2020.csv`.

These checks assess geometric and area consistency. They are not equivalent to thematic validation of flood or vegetation classification accuracy and do not prove that every classified cell is correct on the ground.

### 9.10 `10_Final_Results.R` — Prepare the Final Results

- Reads the `Area_Validation_2020.csv` validation table.
- Creates a table for each locality containing study area, flood area, vegetation area, overlap area, and overlap percentages.
- Calculates the total row by summing areas first, then calculating percentages from the aggregated totals.
- Exports `Final_Results_2020.csv` and `Final_Results_2020.xlsx`.
- Requires the `openxlsx` package for Excel export.

### 9.11 Support Files

| File | Use |
|---|---|
| `RStudio_Import_And_Check_Exports.R` | Helps inspect and import exported files. |
| `RStudio_Packages_Setup.R` | Helps prepare the required packages. |
| `RStudio_Project_Paths.R` | Helps check project paths. |

These are helper files, not additional mandatory analysis stages.

## 10. Recommended Execution Order in RStudio

Before running the scripts:
1. Extract the project to a stable folder.
2. Open `White_Nile_Flood_Agriculture_Project.Rproj`; do not start by opening an individual R file from outside the project.
3. Confirm that the required files exist in `01_Data/01_Raw/`.
4. Run scripts from the project root so that relative paths work correctly.

Recommended workflow:

1. `01_Setup.R`
2. `02_Import_GEE_Data.R`
3. `03_Spatial_Analysis.R`
4. `04_Impact_Analysis.R` when the supporting CSV summary is needed
5. `05_Maps_and_Visualization.R`
6. `06_Area_Quantification.R`
7. Fix the file-name mismatch in `07_Comparative_Area_Analysis.R` before running it
8. `08_Results_Visualization.R` after the correct comparison table is available
9. `09_Area_Validation.R`
10. `10_Final_Results.R`

Do not run the scripts randomly or assume they are all independent. Some scripts depend on outputs created by earlier scripts. Since the results and dashboard already exist, you do not need to rerun the entire workflow merely to open the dashboard or review the report.

---

# Part IV: Outputs and Results

## 11. Maps and Charts: `03_Outputs/01_Maps/`

Files include:

| File | Content |
|---|---|
| `Aj_Jabalain_Overlap_2020.png` | Overlap map for Aj Jabalain. |
| `Um_Rimta_Overlap_2020.png` | Overlap map for Um Rimta. |
| `Figure_01_Flood_Area_2020.png` | Potential flood area chart. |
| `Figure_02_Vegetation_Area_2020.png` | Mapped vegetation area chart. |
| `Figure_03_Flood_Vegetation_Overlap_2020.png` | Flood–vegetation overlap chart. |
| `Area_Comparison_2020.png` | Area comparison chart. |
| `Flood_Area_Comparison_2020.png` | Flood-area comparison. |
| `Vegetation_Area_Comparison_2020.png` | Vegetation-area comparison. |
| `Overlap_Area_Comparison_2020.png` | Overlap-area comparison. |
| `Potential_Overlap_2020.png` and `Potential_Overlap_2020_Final.png` | Additional overlap maps/outputs. |

Some charts may have similar names or purposes because they were produced during different preparation stages. Use the maps and charts that have been reviewed and approved for the report and dashboard. Do not delete additional files before confirming that they are not being used.

## 12. Tables: `03_Outputs/02_Tables/`

| File | Purpose |
|---|---|
| `Area_Comparison_2020.csv` | Area comparison between the localities. |
| `Area_Validation_2020.csv` | Results of area and consistency checks. |
| `Final_Results_2020.csv` | Final results table in CSV format. |
| `Final_Results_2020.xlsx` | Final results table in Excel format. |
| `Overlap_Area_2020.csv` | Overlap area. |
| `impact_summary_2020.csv` | Summary of supporting statistics. |

## 13. Approved Final Results for 2020

All areas are reported in hectares (ha).

| Indicator | Aj Jabalain | Um Rimta | Total |
|---|---:|---:|---:|
| Study Area | 397,369.000 | 316,852.200 | 714,221.200 |
| Potential Flood Area | 1,076.666 | 2,899.489 | 3,976.155 |
| Mapped Vegetation Area | 187,744.100 | 6,262.207 | 194,006.307 |
| Flood–Vegetation Overlap | 82.558326 | 1.308576 | 83.866902 |

Overlap percentages:

| Percentage | Aj Jabalain | Um Rimta | Total |
|---|---:|---:|---:|
| Overlap ÷ Potential Flood Area | 7.668% | 0.045% | 2.109% |
| Overlap ÷ Mapped Vegetation Area | 0.044% | 0.021% | 0.043% |

The total is calculated by summing the areas across the two localities first, then dividing the total overlap area by the corresponding aggregated area. The total percentages are not calculated as simple averages of the locality percentages.

## 14. How to Interpret the Results

- The recorded Potential Flood Area is larger in Um Rimta than in Aj Jabalain.
- The Mapped Vegetation Area is substantially larger in Aj Jabalain than in Um Rimta.
- The total spatial overlap between the two layers is 83.866902 ha.
- These indicators describe the spatial distribution of the layers as classified in the data. On their own, they do not demonstrate that damage or agricultural losses occurred.

### Validation Limits

A result such as `Invalid overlap cells: 0`, if recorded in an earlier execution log, indicates that no overlap cells violated the logical rule used to construct the intersection layer. Comparing areas with the boundaries and checking raster geometry can also help identify consistency errors. However, these checks do not establish thematic classification accuracy. Thematic validation requires independent reference data, validation samples, and suitable accuracy metrics.

---

# Part V: R Shiny Dashboard

## 15. The `04_Dashboard/app.R` File

This application displays the project's 2020 indicators. It does not reprocess satellite imagery when launched; it uses final figures embedded in the code and reads the two locality maps from `03_Outputs/01_Maps/`.

### Dashboard Components

1. **Locality Filter:** select Both localities, Aj Jabalain, or Um Rimta.
2. **KPI Cards:** study area, potential flood area, vegetation area, and overlap area.
3. **Overview:** three comparative charts for the indicators.
4. **Maps:** display the overlap maps for Aj Jabalain and Um Rimta.
5. **Results:** results table and overlap percentages.
6. **Download CSV:** download the displayed results.

### Launching the Dashboard

1. Open the `.Rproj` file in RStudio.
2. Open `04_Dashboard/app.R`.
3. Make sure the required packages are installed:

```r
install.packages(c("shiny", "ggplot2"))
```

4. Click **Run App**.
5. If a map does not appear, check that the following files exist at the specified path:
   - `03_Outputs/01_Maps/Aj_Jabalain_Overlap_2020.png`
   - `03_Outputs/01_Maps/Um_Rimta_Overlap_2020.png`

### Updating Dashboard Results

The figures are hard-coded in `app.R`. If the results change in the future, update the figures in the code or modify the application so that it reads the final results table directly. Updating the CSV or Excel file alone will not automatically update the dashboard figures in the current version.

## 16. Final Report

File:

`White_Nile_Flood_Agriculture_Final_Report_2020.docx`

This report brings together the project description, methodology, results, and maps. Before issuing a revised report, ensure that its table values match `Final_Results_2020.csv` and that layer names and terminology are consistent, especially the use of **Potential Flood Area** and **Mapped Vegetation Area**.

## 17. Project Checklist Before Sharing

- [ ] Open the `.Rproj` file successfully.
- [ ] Confirm that all Shapefile sidecar files are present.
- [ ] Confirm that the original GeoTIFF files are present.
- [ ] Confirm that raster layers have compatible CRS and grids before performing the intersection.
- [ ] Check binary value coding before using the `== 1` condition.
- [ ] Review file names and paths in the scripts before rerunning them, especially `07_Comparative_Area_Analysis.R`.
- [ ] Ensure that final results match across CSV, Excel, the report, and the dashboard.
- [ ] Confirm that both locality maps appear in the dashboard.
- [ ] State clearly that the results refer to 2020 and are exploratory spatial indicators.
- [ ] Do not describe the overlap as confirmed agricultural losses.
- [ ] Do not treat the selection of three flood events as complete while the event register remains Pending.

## 18. Completed and Incomplete Work

| Stage | Status based on the current project files |
|---|---|
| Study-area setup and inspection in GEE | Setup and inspection scripts are available; the correct Asset must be imported when rerunning. |
| Sentinel-1, Sentinel-2, and CHIRPS availability checks | Availability-check scripts are available. |
| Terrain and permanent-water display | Script is available. |
| 2020 flood and vegetation layers | GeoTIFF files are available in Raw and Processed. |
| Creation of the overlap layer in R | Execution script is available and the processed layer exists. |
| Area calculation and comparison | Scripts and result tables are available; review path notes before rerunning. |
| Maps and charts | PNG files are available. |
| Final report | DOCX file is available. |
| Shiny dashboard | Application is available and the user has successfully run it. |
| Selection of three flood seasons | Incomplete; the event register is still Pending. |
| Independent thematic validation of classification accuracy | Not documented as completed in the current files. |

## 19. Recommendations for Maintaining the Project

- Keep a backup copy before changing scripts or data.
- Do not delete Raw files after creating Processed data; Raw files are the reference inputs.
- Do not separate an individual Shapefile component from its companion files.
- Do not rename files or folders without updating the paths in the scripts.
- Run scripts from the RStudio project root so relative paths work correctly.
- Record any changes to the time period, study boundaries, classification thresholds, or resampling method.
- When data or results are updated, update the tables, report, and dashboard together.

---

**End of Guide — White Nile Flood & Agriculture Project**
