# Autonomous helicopters

[Flight views](../verification/helicopter-transforms.jpg) and [motion checks](../test-reviews/hospital-flight-cycle.md#helicopter-transforms-during-play) cover the assembled aircraft on their routes. Scores use the weakest axis. The photos guide the visual comparison. They do not establish exact dimensions or a match to a particular airframe.

## Police patrol

The [Bell Swedish police photograph](https://es.bellflight.com/products/bell-429) shows the dark continuous window band, light upper fuselage and strong blue lower body. The initial review found a rounded canopy, visible crew, skid tubes, door pulls, engine vents and a readable side marking. The blue and white areas are distributed differently. The broad clear windows expose sparse equipment and pale seat backs. The fuselage lacks the reference’s prominent search equipment and contrasting belly details. Check cockpit framing and underside fittings before increasing the provisional 60/100.

### Observation camera and cabin

[Comparison](../verification/patrol-cabin.jpg) with the old model on the left. The [Bell public safety photographs](https://www.bellflight.com/missions/public-safety-helicopters) informed the camera below the nose. A stepped collar connects the two-lens housing to the fuselage. The camera is fixed scenery. Dark pillars and opaque blue rear glazing separate the passenger area from the clear cockpit. The white roof and aft panel follow the Swedish reference. The turbine cover and tail still differ. The lenses have no internal optics and the cockpit still needs equipment detail. Material and likeness rise to a provisional 65 each.

Blender and Bob checks covered the source and exported mesh. The collar crosses the fuselage and the four open seal strips sit 6–10 mm outside the skin at sampled vertices and face centres. Both helicopter builders now use the same projected seals. Regenerating the medical model repacked UVs, with no change to poses or geometry. Its shipped file stays unchanged. All retained patrol nodes have matching transforms and sorted triangle vertex positions. The step ribs and intake louvers are joined per side. The patrol GLB drops from 154 to 130 meshes and from 49,580 to 44,972 triangles.

Pinned Godot NG on Linux, Compatibility with llvmpipe at 960 × 760. Both imports use the project surface finish script. Discarded an earlier pass missing that script. Each cell gives the median milliseconds per frame across four 20-frame blocks per version with four settling frames per block. The second pass reverses the order. The first pass briefly overlapped a portrait capture on separate CPU cores.

| View | Draws | Old → revised | Reverse, old → revised |
| --- | ---: | ---: | ---: |
| Doors | 96 → 76 | 36.98 → 33.86 | 33.45 → 29.47 |
| Under nose | 160 → 140 | 29.52 → 26.75 | 30.58 → 27.19 |
| Whole aircraft | 160 → 140 | 16.12 → 15.75 | 9.60 → 9.54 |
| Distant | 160 → 140 | 6.66 → 6.70 | 6.68 → 6.81 |

The hospital flight scenario passed three circuits with at least 15.66 m separation on the measured axes. All 7,440 steps matched the previous flight trace for transforms, audio, landing light and beacon. The close views improved in both orders. Distant frames cost slightly more. This isolated comparison cannot establish city FPS or Windows performance.

## Hospital service

The [Stockholm ambulance helicopter photograph](https://www.sverigesradio.se/artikel/kvinna-hittad-svart-skadad-utomhus-till-sjukhus-med-helikopter) shows a yellow body with a green roof and green checks along the lower edge. The game carries this pattern around the doors and has a shrouded tail rotor, skid steps, landing lights and a working cockpit display. The roof fairing appears smooth and simplified. In the initial review at the approach angle the side glazing takes on too much yellow and the fine door seams break into dots. The medical markings lose contrast in direct sun. Provisional 60/100 pending a glazing and panel seam pass.

### Cabin glazing and door seals

[Before and after](../verification/medical-cabin.jpg) shows the original on the left. The first pair isolates the cabin. The other pairs show hospital approach and flight in the game. The earlier Stockholm reference remains the basis for the dark side band and yellow bodywork.

The cockpit windshield stays transparent. Six opaque smoked panes with rounded corners sit in a rubber surround. This prevents the opposite door handles and yellow paint from showing through the patient compartment. A dark inner lining covers the paint beneath the windshield. Four 24 mm flat gaskets replace tubes along the door openings. Their edges project separately onto the curved fuselage and meet at mitered corners.

The provisional score rises from 60 to 65. The material score rises to 65 because the clear and privacy glazing now read separately under sunlight. The fairing remains plain, the side lettering still loses contrast and the side panels simulate tinted glass with an opaque surface. Fine edges still alias at distance.

Blender 5.3.1 checks on the source and reimported GLB found six window surfaces, four seal loops and one lining. Sampled game mesh vertices and triangle centres were 5.2–9.2 mm outside the shell for windows, 6.2–9.8 mm outside for seals and 10.9–12.9 mm inside for the lining. Bob 1.3.1 found no non-manifold edges on these intentionally open surfaces. Rebuilding also regenerated UVs on 139 unrelated nodes. Their positions, normals, indices and transforms matched. The asset contains no images.

The original seals used 5,824 triangles in total. Their replacement uses 568 seal triangles, 738 lining triangles and 1,200 pane triangles. The full GLB falls from 87,600 to 84,282 triangles. The pinned Godot NG hospital scenario passed glazing, three flight circuits, skid contact, rotor audio, displays and boarding restrictions. All 7,440 recorded steps matched the previous flight trace for aircraft and rotor transforms, audio gains and pitches, landing beam energy and beacon emission.

Linux llvmpipe Compatibility rendered the imported aircraft in isolation with clear cockpit glass, fixed lighting and no crew. Each timing is the median of four 20-frame block means per version after four settling frames. The second launch reversed ABBA BAAB. Frame times were mixed and establish no city or Windows FPS improvement.

| Camera | Draw calls | Submitted primitives | Frame ms | Reverse order ms |
| --- | ---: | ---: | ---: | ---: |
| Near left | 260 → 258 | 48,948 → 45,758 | 15.77 → 15.69 | 22.81 → 22.51 |
| Near right | 314 → 312 | 52,588 → 50,126 | 20.30 → 19.83 | 22.76 → 23.18 |
| Front quarter | 333 → 331 | 36,810 → 36,596 | 15.53 → 15.57 | 15.66 → 15.69 |
| Distant rear | 333 → 331 | 27,644 → 27,706 | 10.90 → 11.59 | 14.49 → 10.11 |
