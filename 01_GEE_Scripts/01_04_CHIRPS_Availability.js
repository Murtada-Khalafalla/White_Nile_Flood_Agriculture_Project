// 01_04 - CHIRPS daily rainfall availability check
// Requires imported boundary variable: studyArea

var chirps = ee.ImageCollection('UCSB-CHG/CHIRPS/DAILY')
  .filterBounds(studyArea)
  .filterDate('2019-01-01', '2025-01-01');

print('CHIRPS daily image count:', chirps.size());
print('CHIRPS first images:', chirps.limit(5));
