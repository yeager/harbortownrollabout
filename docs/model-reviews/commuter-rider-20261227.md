# Commuter and café courier

Both traffic cyclists now use the second fictional adult from the [Tripo resident pilot](tripo-resident-pilot-20261226.md). The café courier uses the same rig standing beside the bicycle. No photos, private player avatars or additional generation credits were used. The existing hand-painted-looking olive pullover, dark trousers and hair come from the generated texture.

The [commuting posture reference](https://www.lecyclo.com/es-es/blogs/conseils/s-habiller-pour-aller-au-travail-a-velo-astuces-pour-le-velotaf), [Gazelle city bikes](https://www.gazellebikes.com/en-gb/bikes/retro-bikes) and [Selle Royal Vivo Moderate](https://www.selleroyal.com/nl-nl/products/zadels-vivo-moderate-zwart-84f2hr0a08x14) informed the riding position, frame and flared seat. No reference artwork is embedded.

## Geometry and fitting

Tripo H3.5 text generation, P2 retopology and Mixamo preset rig. Source GLB SHA-256 `d495f5aee2d3196729b8705099e55ec703314d70e2bef5daa742cc950477dbcc`. The shipped derivative retains the 65 bones, skin weights and 24,472 rider triangles. It uses generic material names and 1024-pixel maps resized with Lanczos. Bob 1.3.1 found 284 open and 28 non-manifold edges on the original and the derivative. Blender 5.3.1 reimported both. The auxiliary bone display sphere is excluded from the rider count.

The [generator](../../tools/build_environment.py) builds the bicycle and helmet without the old round figure. The saddle now has a narrow nose, rear padding and support rails. Triangulating both folded guard caps across the sheet thickness removed a zero-area triangle on the rear guard. Blender reimport counted 125 bicycle meshes with UVs, 25,064 triangles and zero faces under 1e-12 square units. Bob found closed saddle, stays and guards with no non-manifold edges.

The [rider script](../../scripts/bicycle_pedals.gd) bends the hips and spine, keeps the gaze ahead and fits the wrists, knuckles and fingers to the grips. The first render left both wrists short of the handlebar. A second fit corrected the reach. Keeping the original two-sided material covered a shoulder gap visible in the single-sided trial. The seated riders use a shared 128-interval leg rotation table indexed by road distance. The stationary courier keeps both feet on the pavement, holds the bike with one hand and looks toward the street.

![Traffic cyclists and stationary café courier in daylight](../verification/commuter-rider-20261227.jpg)

## Runtime and review limits

Godot NG 26443087b on AMD Linux. Captured six 960 × 760 daylight views under software OpenGL with a 105 m camera far plane. The front and rear views include a 0.67 m pedal advance. The courier wears a yellow helmet and turns toward the street. The two moving riders still look alike. The torso stays fixed as the legs cycle, the helmet has simple vents and the shoulder fold remains sharp in close-up. The overall estimate is 65/100 using the weakest axis. Night, rain and crowded views need a separate review.

| Axis | Estimate | Evidence |
| --- | ---: | --- |
| Silhouette | 80 | Human waist and shoulders, bent elbows and visible saddle support |
| Detail | 75 | Individual fingers, facial features, rails and chin straps, simple helmet |
| Colour | 70 | Legible against asphalt, repeated olive jersey |
| Materials | 65 | Textured clothing and skin, strong highlights on hair and helmet |
| Likeness | 75 | Recognisable commuter posture, limited upper-body movement |
| Integration | 70 | Seated grip and crank motion, planted courier, repeated identity |

The original scene at 6de6547d used 166 mesh instances with pedals. The replacement uses 130. The new rider adds net geometry, with 49,536 bicycle and rider triangles before runtime fittings versus 38,548 originally. Six alternating 2,000-call blocks at 0.045 m per advance measured 2.31–2.36 µs per original call and 1.78–1.84 µs for the new version. Solving inverse kinematics every call had cost 4.43–4.57 µs. This isolated script timer excludes initialization, skinning, rendering and frame scheduling. No overall FPS or Windows claim follows.

The final export passed traffic_turn_indicators, vehicle_occupancy, junction_queue, carton_audio and vehicle_gallery_drive. Each cyclist ran through a full forward and reverse turn with 256 intervals per direction and two stopped samples. The test checks ankle targets to 1 mm in model space, segment lengths, crank endpoints and middle knuckle proximity. It does not measure skin penetration or guarantee hand contact at every fingertip.
