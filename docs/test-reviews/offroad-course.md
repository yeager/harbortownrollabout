# Off-road course and road vehicles 77–85

Linux, Godot NG 4.8 build 26443087b. The headless scenarios ran with isolated user data via tools/run_godot_scenario.py. The stationary [driver views](../verification/road-77-85-drivers.jpg) and cockpit checks used the Compatibility renderer on Mesa llvmpipe. These checks cover geometry and gameplay. Hardware performance and Windows remain untested here.

## Course

In tests/offroad_course.gd the motocross bike, ATV and trail buggy each started at the course through their menu card. Automatic heading kept them on the test line while the driving code supplied propulsion. All three passed 12 gates, jumped twice, collected the prize and received a receipt naming the selected vehicle. The largest measured ground gap outside jumps was 0.029 mm, using hub height minus rolling radius. All three completed the phone activity, hitting three cushion rows and landing on the stack. The original monster_course and cushion_party scenarios also passed.

## Driver fit and access

The driver sheet shows Axel on the left and Alma on the right, in road ID order. Both had a clear forward view of traffic in the 18 cockpit captures. The camera tests checked placement within 1 mm of the eye target. The smallest measured head clearance was about 7.5 mm for Axel in the buggy. The six new closed vehicles had 24–46 mm for Axel after the seats were lowered.

The tuk_tuk scenario measured less than 0.001 mm between hand and grip anchors and less than 0.001 mm maximum rolling contact error over 1,200 bridge samples. The motocross test checked both hands within 2 mm at steering changes. These measurements concern anchors and rolling radii. They do not measure finger contact or tire deformation.

The everyday_cars, vehicle_occupancy, fleet_parking, fleet_home_registry, fleet_rollback_home_probe and parcel_vehicle_missions scenarios passed. Occupancy covered 172 driver and road vehicle combinations. The western parking test drove seven vehicles out of their bays.

## Gallery checks

All 86 road selections started, moved, steered, braked and reversed in vehicle_gallery_drive. All three special cards also started their activities. Gallery verification initially failed for the existing hooklift truck because each chassis duplicated the same closed tire material. Sharing one culled copy per source material restored identity while preserving separate seals and cables. Matched 960 × 760 hooklift captures had identical pixels and hooklift_drive passed. The audio checks covered 86 player vehicles and 18 traffic variants.

The six translation catalogs each had 1,335 entries. Automated checks verified coverage and unique vehicle labels. Swedish lint reported 19 existing warnings and the spelling tools flagged Tuk-tuk, Terrängbuggy and V12. Those three labels were retained after review.
