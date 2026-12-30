# Slatted seats at the four tram stops · 19 December 2026

The shelters already had three timber backrest boards and steel legs. Their seats used a single plain box. The new seat has two 208 mm boards with softened edges, a 14 mm gap, two inset spacers and four tapered bolt heads aligned over the existing legs. The front and rear boards use slightly different honey-brown vertex colours. End grain and lower edges are darker.

## Photographs

The lower photographs in Elin Hulefors, [*Parken Stråket i Hässelby strand*, p. 19 (PDF p. 23), SLU, 2008](https://stud.epsilon.slu.se/12147/1/hulefors_e_171106.pdf#page=23), show a Hags bench with two broad brown seat planks on a painted frame on the left, and older weathered grey and painted green benches on the right. The warm timber, long gap and exposed metal fittings informed the game seat. The photographs show park furniture in Hässelby strand. They do not establish which bench was fitted at a specific tram stop. The game retains its own frame, glass shelter, backrest and dimensions. No source photography is included.

## Asset and integration

- Rebuild with `blender -b --factory-startup -P tools/build_tram_bench_seat.py`. Blender 5.3.1 produced `source_blender/TramBenchSeat.blend` and `environment/tram_bench_seat.glb`. The seat has one surface and 512 triangles, compared with 12 on the previous box. All four stops share one mesh resource.
- The Blender source has 272 vertices in eight closed pieces. Game-profile QA passed on both files. The centre pivot puts the lower edge at −42.5 mm in both, as required by the existing seat transform. GLB reimport reports 515 duplicate vertices where normals and UVs split and no loose vertices. Neither check reported nonmanifold edges, degenerate faces or UV overlap.
- The existing roadside box remains continuous over the gap. Its 430 × 85 × 2,500 mm envelope includes the bolt heads. The visible mesh uses the same centre as that box.

## Runtime checks

In a separate project copy with fresh save profiles, Godot NG 4.8 `a1e61e917` passed `tests/street_tram.gd` including boarding, alighting and pedestrian protection. `tests/tram_platform_alignment.gd` passed 36 placement scenarios for both trains. A graphical Linux OpenGL Compatibility check confirmed the same mesh reference, seat centre, mesh dimensions and original driving obstacle at all four stations. Inspected Verkstadstorget from the front and above the seat, and Lindparken along the platform.

The Blender wireframe review modifier produced extended lines at narrow bevels. A separate projection of the exported triangle edges confirmed that all vertices remain within the stated dimensions. The random-colour views and game captures also show clean edges.

![Front and rear seat boards at Verkstadstorget](../verification/tram-bench-seat-20261219.png)

## Timber revision

[Four platforms before (left) and after (right), 28 December 2026](../verification/tram-timber-20261228.jpg). The previous camera selected an unrelated bench. These views use the platform seats identified by their sibling fasteners, with matching camera offsets and daylight on Godot NG 26443087b, Linux Compatibility, llvmpipe.

Compared with the Hässelby photographs above, the former red seat was considerably darker than its back. One shared finish now runs wood grain along all five boards, varies roughness and retains the cooler metal fittings. The three back boards share a MultiMesh across all four platforms, replacing twelve individual board nodes with four batches. Geometry and collision dimensions stay unchanged. No frame rate inference.

The provisional minimum rises from 45 to 60. The broad board proportions and hardware read clearly. Square backrest edges, repeated grain and absent wear still limit realism. Night and wet-weather appearances remain ungraded.

The platform alignment test passed all 36 train cases and checks shared finish and instance counts at every stop. Graphical execution also verified three board positions and six bolt positions per stop. A standalone headless probe returned identity for a translated instance, so transform assertions require a graphical renderer.

## Anchored frame

[All four stops in daylight and Lindparken at night](../verification/tram-bench-frame.jpg). Old supports on the left. The [Desford steel frame](https://www.broxap.com/desford-i.html) and [surface-mounted flanges](https://www.bench-outdoor.com/sale-36778447-flange-surface-mounted-outdoor-wooden-bench-with-backrest-oem-odm.html) informed the junctions between the wood, steel and ground. The profiles are original. The earlier floor plates started at platform-local Y 0.303 m over the 0.290 m slab. The legs started another millimetre above the plate tops.

Each new pedestal flares onto a bolted flange, widens under the boards and continues up behind the backrest. The plate bottoms now sit at 0.290 m. The supports stop 8.5 mm short of the glass. The first dark coating lost its outline in shadow. Lighter blue-grey vertex colours, fine-grain normals and mapped roughness give a clearer edge. The anchor heads still share the coating response. Repeated timber grain, sharp backrest edges and absent wear limit the provisional score to 65/100.

Rebuild using the Blender command above. Bob 1.3.1 found two watertight meshes in the delivered GLB. Blender 5.3.1 inspected both the source and GLB after reimport. Welding split vertices at 1 µm for inspection found eight closed parts per mesh, outward winding, UVs and no zero-area faces. The supports meet the underside of the timber. Sorted seat triangle positions and node transforms match 71eb5ddd. The original roadside collider and board positions are unchanged.

The four stops share one 440-triangle frame, replacing eight boxes totalling 96 triangles per stop. Each stop now submits one frame surface per pass. The 512-triangle timber seat remains separate. The pinned NG 26443087b platform test checks both flange bottoms against each slab, glass clearance, shared mesh and coating. All 36 alignment cases passed. The street tram test passed all four stops, boarding, alighting and pedestrian protection.

### Frame rendering cost

The first material used triplanar paint detail. Despite fewer submissions, it increased median time in four of five views in both orders. The final material uses the frame UVs for the normal and roughness maps and culls back faces after verifying the winding of every closed piece.

The Linux Compatibility comparison used llvmpipe at 960 × 760 with an 18 m camera far plane and the city paused. At each stop a temporary script switched between the eight original boxes and the joined frame on all platforms. Each version had eight blocks of four measured frames, with four settling draws before each block. The order was ABBA BAAB twice. Times are median milliseconds per frame. Counts include shadows and other visible scenery.

| View | Draws before → after | Frame ms before → after |
| --- | ---: | ---: |
| Verkstadstorget foot | 208 → 195 | 66.30 → 62.47 |
| Lindparken in daylight | 248 → 231 | 97.72 → 93.80 |
| Västra torget | 1,072 → 1,056 | 106.90 → 122.34 |
| Norra allén | 294 → 280 | 65.74 → 66.70 |
| Lindparken at night | 205 → 191 | 82.94 → 83.80 |

Submissions fell in every view. Two views rendered faster, two cost about 1 ms more and the view at Västra torget cost 15.44 ms more. That view also varied considerably between the first and second sequence, with the original frame at 127.99 and 89.85 ms respectively. The geometric fit and reduction in draws are verified. Overall FPS and Windows performance remain open.
