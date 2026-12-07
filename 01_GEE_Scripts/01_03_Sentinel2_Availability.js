// 01_03 - Sentinel-2 availability check
// Requires imported boundary variable: studyArea

var s2 = ee.ImageCollection('COPERNICUS/S2_SR_HARMONIZED')
  .filterBounds(studyArea)
  .filterDate('2019-01-01', '2025-01-01');

print('Sentinel-2 total scenes:', s2.size());
print('Sentinel-2 first scenes:', s2.limit(5));
