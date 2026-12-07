// 01_05 - SRTM DEM and JRC permanent water context
// Requires imported boundary variable: studyArea

var dem = ee.Image('USGS/SRTMGL1_003').clip(studyArea);
var slope = ee.Terrain.slope(dem);

var gsw = ee.Image('JRC/GSW1_4/GlobalSurfaceWater');
var occurrence = gsw.select('occurrence').clip(studyArea);

Map.addLayer(dem, {min: 300, max: 700}, 'SRTM DEM');
Map.addLayer(slope, {min: 0, max: 20}, 'Slope');
Map.addLayer(occurrence, {min: 0, max: 100}, 'JRC water occurrence');
