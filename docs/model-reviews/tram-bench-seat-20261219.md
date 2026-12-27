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
