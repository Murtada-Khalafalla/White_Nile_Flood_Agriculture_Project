// 01_01 - Study area setup
// ACTION REQUIRED: import the verified locality boundary asset in GEE
// and rename the imported variable to studyArea.
// Do not draw approximate boundaries for final analysis.

Map.centerObject(studyArea, 8);
Map.addLayer(studyArea, {color: 'yellow'}, 'Verified pilot study area');

print('Study area feature count:', studyArea.size());
print('Study area sample:', studyArea.limit(5));
print('Study area geometry:', studyArea.geometry());
