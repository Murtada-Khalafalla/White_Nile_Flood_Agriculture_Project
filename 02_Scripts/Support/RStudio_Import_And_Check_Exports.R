# 04_03 - Import and check GEE exports
library(terra)

files <- list.files('01_Data/01_Raw', pattern = '\\.(tif|tiff)$',
                    full.names = TRUE, ignore.case = TRUE)
cat('GeoTIFF files found:', length(files), '\\n')
if (length(files)) {
  print(files)
  sample_raster <- rast(files[1])
  print(sample_raster)
  plot(sample_raster, main = basename(files[1]))
} else {
  message('No GEE GeoTIFF exports found yet. Complete GEE processing and download exports first.')
}
