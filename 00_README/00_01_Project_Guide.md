# White Nile Flood and Agricultural Monitoring Project

## Workflow
Use the same practical separation used in the Noura project:
1. Process satellite data in Google Earth Engine Code Editor (JavaScript).
2. Export final rasters/tables to Google Drive.
3. Import exported data into RStudio.
4. Perform spatial/statistical analysis and prepare outputs in R.
5. Use QGIS only for visual inspection when needed.

Python is excluded. Do not use rgee. GEE scripts remain separate from R scripts.

## Study area
White Nile State, Sudan.
Pilot localities: Um Ramata and El Jabalain (confirm exact boundary names/attributes from the supplied administrative layer).
Kosti-Rabak remains an alternative only if the pilot boundaries/data require it.

## Study period
Main archive: 2019-01-01 to 2024-12-31.
For event-based comparison, select three flood seasons only after checking satellite coverage and independent reference data. Define pre-, during- and post-flood windows for each selected season.

## Data sources
- Sentinel-1: flood/water extent
- Sentinel-2: agricultural/vegetation mapping
- CHIRPS Daily: rainfall context
- SRTM: elevation/terrain context
- JRC Global Surface Water: permanent-water reference
- UNOSAT or local records: independent flood reference, where available

## Start
Open the GEE scripts in `01_GEE_Scripts` in numerical order.
Do not run exports until the study-area asset and event windows have been confirmed.
