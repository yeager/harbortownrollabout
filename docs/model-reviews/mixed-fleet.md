# Gallery slots 12 and 14–20

The [snowmobile through convertible](../verification/mixed-fleet-0.jpg) and [moped through cruiser](../verification/mixed-fleet-1.jpg) sheets show road IDs in daylight. The track coupe row shows the fault before repair. The snowmobile is staged on the same road to inspect its running gear. This gives no snow contact evidence.

| Road ID | Reference | Findings |
| --- | --- | --- |
| 11 | [Snowmobiles](<https://commons.wikimedia.org/wiki/File%3ASnowmobiles_on_Svalbard.jpg>) | Springs and track rollers read well, but the cowl is a large uninterrupted blue surface. The upright rider lacks a helmet and the feet need a closer running board check. |
| 13 | [White track coupe](<https://commons.wikimedia.org/wiki/File%3A2008_white_Porsche_997_GT3_RS.jpg>) | Strong wing, red wheels, recessed ducts and contrasting graphics. Model year differs. The white panels lose separation in direct light. The four detached indicators required new mounts. |
| 14 | [Freezer van](<https://commons.wikimedia.org/wiki/File%3AHemglass_september_2016_bild_2.jpg>) | The blue panels, speakers and menu communicate its role. The grille and front lamps project beyond the flat bonnet and the cab transitions are abrupt. |
| 15 | [Compact convertible](<https://commons.wikimedia.org/wiki/File%3AMini_F57_LCI_Convertible_Cooper_S_Pepper_White_%2813%29.jpg>) | Short stance, circular front lamps and bright surrounds. The rear upper edge looks thin with little folded fabric. The reference shows the roof raised. |
| 16 | [Step-through moped](<https://commons.wikimedia.org/wiki/File%3AHFH808N_1975_Puch_MV50_Moped.jpg>) | Well separated spokes, engine and luggage rack. Rider elbows look stiff and the helmet lacks trim. The reference has different storage equipment. |
| 17 | [Horned monster truck](<https://commons.wikimedia.org/wiki/File%3AEl_Toro_Loco_Monster_Truck_2026.jpg>) | Suspension, side art and chevron tyres give a strong silhouette. Horns and arches look thin and the rubber has little colour variation. |
| 18 | [Converted pickup](<https://commons.wikimedia.org/wiki/File%3AVolvo_740_A-traktor.jpg>) | Credible bed and warning triangle. The cab rear is long relative to the reference and the white doors lose their contours. |
| 19 | [Cruiser](<https://commons.wikimedia.org/wiki/File%3ACadillac_Series_62_Convertible%2C_1960_%286980080238%29.jpg>) and [fin detail](<https://commons.wikimedia.org/wiki/File%3A1960_Cadillac_Convertible.jpg>) | Recognisable long body and paired lights. The game car has slab sides, a thin canopy and little definition between fins and tail panel. |

## Coupe indicator correction

The general bounds included the wing and put the signals outside the nose and tail. The model now uses the local slopes of the moulded apron and smoked rear housing. The gallery test selects each side and tests nine points per housing against the corresponding imported triangles. The Linux gallery run passed all 77 road selections and three special launches.

[Corrected daylight views](../verification/coupe-indicators.jpg) show the right signal active. The bright patch inside the near front duct needs a separate inspection.

## Snowmobile rider revision

The [visor reference](<https://commons.wikimedia.org/wiki/File%3AFixing_the_helmet.jpg>) informed the dark shell and curved screen. The [rider reference](<https://commons.wikimedia.org/wiki/File%3ASnowmobileSkippingCloseupAugust2009WatercrossAtUnion.jpg>) shows the helmet in use. These are visual references only. The game reuses the moped shell with a blue finish and adds a 48-triangle visor on first selection. The wardrobe suppresses ordinary headwear while riding.

[Axel and Alma in the city](../verification/snowmobile-riders.jpg) use the same knee and boot targets in vehicle coordinates. An earlier low knee position let the side panel cut through the trousers despite valid boot and hand positions. The final boot centres are 50 mm farther forward and 31 mm farther out than in the original pose.

The Linux gallery test checks crown clearance and visor visibility after returning from the cockpit. Both boots must overlap a traction bar and reach its height within 5 mm. Both palms must be within 5 mm of the grip targets. The integration estimate rises to 60. The overall estimate stays at 45 because the large blue cowl still has little surface variation. Snow, night and optional private avatars need separate checks.

## Classic cruiser revision

The existing paired bullet lamps are closer to the [1959 rear assembly](<https://commons.wikimedia.org/wiki/File%3A1959_Cadillac_Series_63_Coupe_deVille_%2830783335997%29.jpg>) than the earlier 1960 comparison. The [fin close-up](<https://commons.wikimedia.org/wiki/File%3ACadillac1001.jpg>) shows the tapered surrounds and the way the tip projects behind the lights. The game car remains a generic hardtop. [Matched Godot views](../verification/cruiser-rear.jpg) show the original on the left and the revised geometry before export batching on the right.

The rear now has swept tips, longer lamp surrounds, a folded metal centre panel, and recessed round bumper ends. The handle mounts reach the doors. The Blender game profile passed with warnings including unused slots and wheel n-gons. Both trial and final exports were reimported. Combining fixed trim reduced mesh objects from 163 in the trial to 147 in the final export, compared with 155 originally. All 147 have UVs and no triangle measured below 1e-12 square metres. Geometry grew from 41,262 to 44,324 triangles. Four matched Compatibility views differed by less than 0.004 mean absolute levels per RGB channel on a 0–255 scale after batching. Frame rate impact remains unmeasured.

Provisional likeness rises to 60, shape and detail to 65. The roof remains thin and the flat enamel keeps the overall score at 45. The gallery test checks all four brake lenses against the active brake material.

## Snowmobile fairing

The [Sidewinder trail reference](https://www.yamahamotorsports.com/models/sidewinder-l-tx-gt-eps-24) shows how contrasting side graphics and dark inlets break up a large molded panel. The game keeps its cobalt color and uses an original tapered stripe and graphite vent pattern. The shader varies roughness and suppresses clearcoat over the grille. Both sides use the same local coordinates. No new mesh or decal pass.

[Matched views](../verification/snowmobile-fairing-20261228.jpg) show the original on the left and revised finish on the right. The upper pair uses Axel on dry ground, the lower pair Alma with the ground snow uniform set to one. The vent slats remain visible in shade. The side profile still shows a hard crease in the shoulder and the inlet has no physical depth. Material response rises from 45 to 50. Modeled detail stays at 55.

The targeted vehicle_gallery_drive test selected Snowmobile, checked both parked and player finishes, drove, steered, braked and reversed. The static visual comparison does not establish snow traction or moving highlight quality.

Linux Godot NG 26443087b, Compatibility, llvmpipe with eight workers at 900 × 720. The city was paused for the comparison. A restored the previous clearcoat material on the player fairing. B used the revised shader. The two fresh profiles used ABBA and BAAB. Each block settled for three frames and measured eight consecutive frames. Values are mean milliseconds per frame, with 32 measured frames per finish per view across both runs.

| View | ABBA A | ABBA B | BAAB A | BAAB B | Draws A and B |
| --- | ---: | ---: | ---: | ---: | ---: |
| Dry quarter | 55.85 | 52.26 | 53.82 | 55.43 | 3192 |
| Dry side | 47.89 | 44.54 | 49.18 | 45.08 | 1468 |
| Snow quarter | 53.37 | 52.21 | 54.07 | 52.88 | 3202 |
| Snow side | 47.87 | 44.21 | 48.12 | 44.74 | 1477 |

Both side views and the snowy quarter were faster in both orders. The dry quarter reversed direction. These short software-rendered samples cannot establish a general GPU or Windows speedup.
