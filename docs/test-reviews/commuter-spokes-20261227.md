# Commuter spoke rendering

Keep the separate imported spokes at c05cba61. The trial replaced twelve mesh instances per rotating wheel with one MultiMesh using the first spoke's mesh, material and distance LODs. The parked courier grouped all 24. Spoke bounds and materials matched but the imported vertex arrays and LOD thresholds were not identical. No change to wheel motion, tyre shape, lamps or brakes.

## Moving camera subjects

Pinned Godot NG 26443087b on Linux, Compatibility, Mesa llvmpipe with eight workers, Xvfb 960 × 760, uncapped. Start the city with seed 74 and freeze processing. Follow the second bicycle with a fixed camera looking at model point (0, 1.08, 0). Exchange original and grouped spokes under the same two wheel pivots. Remove the unused set from the tree. Each view used eight blocks in ABBA BAAB order with the original first. Allow six warm frames, then time 36 frames. At frame i use i × 0.074 radians of wheel spin and i × 0.114 radians of pedal phase. Compare the last frame of each configuration.

| Camera in model space | Far plane | Draws before / after | Mean ms before / after | Changed pixels |
| --- | ---: | ---: | ---: | ---: |
| (-2, 1.3, 1.8) | 5 m | 318 / 274 | 39.079 / 39.587 | 19 |
| (3, 1.4, 6) | 65 m | 794 / 739 | 68.737 / 68.777 | 0 |

An isolated bicycle dropped from 130 to 108 draws. At orthographic sizes 2.5, 6 and 15, the moving isolated means were 13.178 / 13.387, 7.828 / 7.684 and 5.260 / 4.893 ms over 64 frames per block. That temporary standalone harness instantiated the main scene outside the tree and reported leaked resources at exit. The loaded city run shut down cleanly and did not reproduce a frame-time benefit.

The graphical traffic indicator scenario checked all moving spokes against hub and rim radii of 55 and 398 mm within 1 mm. The dummy headless renderer returns identity for MultiMesh instance transforms, so only the graphical run established those positions. Headless traffic indicator, junction queue and carton delivery checks passed on the trial. The trial code and its temporary checks were removed. Revisit only with new evidence such as a hardware profile identifying submission work on these wheels. No Windows or GPU timing claim follows.
