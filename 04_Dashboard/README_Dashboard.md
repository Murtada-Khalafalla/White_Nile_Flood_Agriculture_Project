# White Nile Professional Dashboard

## Run
1. Open `White_Nile_Flood_Agriculture_Project.Rproj` in RStudio.
2. Open `04_Dashboard/app.R`.
3. If packages are missing, install them using the message printed by the app.
4. Click **Run App**.

## Recent fixes
- Replaced the CARTO basemap (which displayed `API KEY REQUIRED`) with standard OpenStreetMap tiles.
- Kept Esri World Imagery as the satellite basemap option.
- Increased chart top margins and y-axis headroom; enabled labels outside bars without clipping.
- Added visible percentage labels to overlap-ratio charts.
- The approved 2020 statistics and original raster data were not changed.

The dashboard requires an internet connection to load online basemap tiles. Raster overlays are read from `01_Data/02_Processed/`.
