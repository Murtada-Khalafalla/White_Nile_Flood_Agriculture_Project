// 01_02 - Sentinel-1 availability check
// Requires imported boundary variable: studyArea

var startDate = '2019-01-01';
var endDate = '2025-01-01';

var s1 = ee.ImageCollection('COPERNICUS/S1_GRD')
  .filterBounds(studyArea)
  .filterDate(startDate, endDate)
  .filter(ee.Filter.eq('instrumentMode', 'IW'))
  .filter(ee.Filter.listContains('transmitterReceiverPolarisation', 'VV'));

print('Sentinel-1 total scenes:', s1.size());
print('Sentinel-1 first scenes:', s1.limit(5));
print('Available years:', ee.List.sequence(2019, 2024));
Map.centerObject(studyArea, 8);
