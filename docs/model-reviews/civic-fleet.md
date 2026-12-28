# Gallery slots 29–36

The [first sheet](../verification/civic-fleet-0.jpg) and [second sheet](../verification/civic-fleet-1.jpg) are daylight game captures in road ID order before the paver repair. The photographs establish vehicle class and design proportions. The model years, paint schemes and axle counts vary. The tipper and mixer share a very similar cab, so their front lighting and grille deserve a joint review.

| Road ID | Reference | Assessment |
| --- | --- | --- |
| 28 | [Compact MPV](<https://commons.wikimedia.org/wiki/File%3AFiat_Multipla_1998.JPG>) | Distinct raised lamps, high glass line and broad cabin. The front bumper appears thick and the rear uprights blend into the windows. |
| 29 | [Classic saloon](<https://commons.wikimedia.org/wiki/File%3AVolvo_343_%286380200313%29.jpg>) | Close rear hatch angle and short overhang. The tail clusters appear small and the orange body has little separation around the wheel openings. The reference has an accessory rear louvre. |
| 30 | [Family estate](<https://commons.wikimedia.org/wiki/File%3A2017_Volkswagen_Passat_Estate.jpg>) | Strong roof rails and long side window shape. The rear lights are shallower than in the photograph. White upper panels lose definition in direct sun. |
| 31 | [Tipper](<https://commons.wikimedia.org/wiki/File%3A224-365_Scania_R440_8X4_Tipper.jpg>) | Good bed depth and headboard. The cab has a slab front, a simple horizontal grille and very little contrast between lamp tiers. The reference carries an extra axle. |
| 32 | [Blade and tracks](<https://commons.wikimedia.org/wiki/File%3ACaterpillar_D6_bulldozer_VA1.jpg>) and [side mechanism](<https://commons.wikimedia.org/wiki/File%3ACaterpillar_D6D_Bulldozer.jpg>) | Convincing blade wear, bolts and rollers. The dark rectangular cab and plain rear panel lack the depth of the exposed mechanical assemblies. Compare the working gear separately from the enclosed game cab. |
| 33 | [Silver coupe](<https://commons.wikimedia.org/wiki/File%3AMercedes-AMG_SLS.jpg>) and [side profile](<https://commons.wikimedia.org/wiki/File%3ASLS_AMG.jpg>) | Long bonnet and short tail are recognisable. The roof shoulders and glass corners are angular, the doors show a strong rectangular recess and the satin finish looks flat over the wings. |
| 34 | [Side view](<https://commons.wikimedia.org/wiki/File%3AVOGELE_Road_Paver_SUPER_1603-2_owned_by_van_Gelder_pic1.JPG>) and [hopper](<https://commons.wikimedia.org/wiki/File%3AV%C3%B6gele_SUPER_1800-3i%2C..jpg>) | Detailed conveyor, work platform and handrails. The hopper wings have flat top edges and relatively little liner wear. The side reference uses wheels. |
| 35 | [Concrete mixer](<https://commons.wikimedia.org/wiki/File%3AClean_concrete_mixer_truck.jpg>) | Drum rings, chute and ladder give a clear silhouette. The drum looks clean and uniformly glossy around its seams and the cab lamps need more definition. |

## Asphalt paver signals

[Corrected right signal in the city](../verification/paver-indicators.jpg). The previous generic front indicators missed the angled wings. The new front flashes use the imported amber hopper marker meshes. The rear signals sit on the screed face, leaving the red end reflectors intact. The pinned Linux paving test checked each direction, laid 25 metres, completed the roller passes and restored the finished road, reward and receipt.

## Gullwing roof

Road ID 33 rose provisionally from 45 to 55/100 against the two side photographs above. The [paired views](../verification/gullwing-roof.jpg) show the original on the left and revision on the right under identical directional light. The hinged panels now follow the central crown at ten stations. Sharper normals at the return edges remove dark wedges from the roof and the side view. The [daylight drive](../verification/gullwing-city.jpg) shows a more neutral silver with stronger reflections. The lower door recess, angular pillars and plain rear fascia still limit likeness.

Blender 5.3.1 reimport counted 188 meshes in both versions, with 173 carrying UV maps versus 158 previously. Triangle count increased from 43,246 to 43,906. The game QA profile still reports 44 errors including zero-area body UVs. The two rear glass and pillar overlap reports cleared. Both exports contain 48 faces below 1e-12 square metres. These checks do not establish a frame rate change.

The pinned Linux gallery test passed all 77 road vehicles and three special launches, including parked and driving hinge angles, steering and wheel rotation for this coupe.

## Family estate finishes

The [white estate rear view](https://jammer.ie/vehicle/691812-volkswagen-passat-2018) shows distinct creases above the rear wheel and dark red lens surrounds. The [studio comparison](../verification/estate-finishes.jpg) shows the original on the left. The import adjusts the enamel reflectance and roughness and deepens the red of all nine lenses. Fully white pixels in the final sunlit rear view fell from 102,288 to 50,175. The roof still clips and the rear lamp shape remains shallow. Material response rises from 50 to 55 for a provisional **55/100**. Wet paint and nighttime comparison remain open.

Only the four tyre meshes cull back faces. Wheelhouse liners and window seals retain the shared two-sided rubber. The estate wheel test checked the imported finishes, moving wheels and dirt response. The paint workshop regression also passed.

Linux Godot NG 26443087b Compatibility on llvmpipe with eight workers, isolated GLB with and without the post-import script, ABBA BAAB per view, four settling and twelve timed frames per block. In picture order mean ms/frame changed from 30.52 to 29.73, 22.24 to 20.10, 25.94 to 25.14, 25.90 to 24.22 and 27.82 to 27.27. Draw counts remained unchanged. This measures the isolated car only.
