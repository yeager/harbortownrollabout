# Red triplane

The [fitted Tripo airframe](../../vehicle_bodies/museum_triplane.glb) hangs above the rear west side of the aviation museum. Its museum plaque reads **Fokker Dr.I**. The ten previous exhibits keep their locations. A source comparison with the fitted fleet disabled retains those ten exhibits.

## Shape and finish

The [Great War Flying Museum specifications](https://greatwarflyingmuseum.org/the-aircraft/fokker-dr-i/dr-i-description-and-specifications/) provide dimensions for a Dr.I family comparison. The [museum replica](https://greatwarflyingmuseum.org/the-aircraft/fokker-dr-i/) and [airborne side view](https://www.boldmethod.com/learn-to-fly/aircraft-systems/aileron-horns/) show the three staggered wings, short fuselage, red paint and pale tail. The game model represents the aircraft family without claiming a particular serial number.

| Dimension | Reference | Game mesh |
| --- | ---: | ---: |
| Span | 7.190 m | 7.190 m |
| Length | 5.770 m | 5.717 m |
| Height | 2.946 m | 2.933 m |

The fit aligns the outer wing tips and levels both tyres and the tail skid. It applies the rotation to the normals and scales uniformly to the reference span. The reduced mesh has 99,860 triangles and 66,294 vertices. Its material uses three embedded 2048 × 2048 maps for colour, roughness and metallic response, and normals. Removing source identifiers left the mesh and texture bytes unchanged. The Khronos validator reported zero errors and one warning about tangent generation at load time.

The strongest features are the three-wing silhouette, wheel covers and contrasting tail. The main wheels remain slightly staggered and the upper wing has some residual twist. Inspect the generated lettering, struts and fabric highlights before raising the detail or material score.

## Installation checks

The exhibit origin is at local coordinates (−15.3, 5.55, 11.3) m. Three suspension cables start at measured vertices on the upper wing and rear fuselage. The right and rear beam attachments straddle the overhead strip light. Sampling 4,000 positions per cable gave a minimum centreline distance of 0.165 m to the nearest light housing.

Run `tests/aviation_museum.gd` with `HARBORTOWN_VEHICLE_BODIES=res://vehicle_bodies` to check the assembled exhibit, attachment points, clearances, lighting, translated signs and visitor routes. Repeat without fitted bodies for comparison. The catalog and texture checks are in `tests/vehicle_body_catalog.gd` and `tests/fitted_body_detail.gd`.

The Linux NG 26443087b scenarios passed with eleven fitted-fleet exhibits and ten stock exhibits. Minimum measured overhead clearance was 5.56 m and 5.72 m respectively. The tests checked lamp clearance along the three new cables, overlap between aircraft, label fit in seven languages, shadow transitions and the walking route.

Three in-game views from the packed Linux build confirmed the suspended silhouette, Swedish sign and visitor sightline. The wing highlights look too glossy and the fuselage lettering is distorted. Detail limits the provisional score to 64/100.

## Red fabric finish

The [museum replica](https://www.eaa.org/eaa-museum/museum-collection/aircraft-collection-folder/fokker-redfern-dr-i-triplane-replica---n105rf) and [painted triplane photographs](https://silverhawkauthor.com/aviation/warplanes-of-germany-luftstreitkrafte-aircraft-1914-1918/) informed the broad highlights over the wing ribs. The roughness is an artistic estimate. The red mask ramps smoothly from 0.04 to 0.28 excess red over the stronger of green and blue in the colour texture. At full coverage the new roughness is 0.425 + 0.575 times the old value and the metallic response falls to zero.

Across 2,198,880 strongly red texels the median roughness rose from 0.169 to 0.522. Among 809,528 texels below 10 levels excess red it moved from 0.224 to 0.227 after JPEG encoding. The packed surface map grew by 140,324 bytes. The other six buffer views including all geometry, colour and normals are byte-identical.

Five matched Linux Compatibility views with NG e6772c032 retained identical draw and primitive counts per pair. The upper wing no longer reflects sharp patches of ceiling. The darker middle wing still has bright highlights at close range. The Khronos validator reported zero errors and the existing tangent generation warning. On pinned NG 26443087b the fitted detail, catalog and museum scenarios passed. The material rating rises to 68. Detail still limits the model to 64.
