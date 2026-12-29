# Visibility behind the three shop buildings

North Cream, North Clay and West Workshop each have a solid lower box and a smaller penthouse. Use their authored dimensions before plaster mesh merging, inset each face by 18 cm and register six boxes through the existing building occlusion setting. The combined bounding box would hide part of the terrace. No collision or appearance changes are intended.

Pinned Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers at 960 × 760. Pause the daylight city, set vertical FOV to 55 degrees and far distance to 95 m. Toggle only the six boxes. Warm both states, then run on/off/off/on followed by off/on/on/off. Settle 24 frames at each start, then time 49 frames per traversal. Compare RGB every sixth frame across the first four measured traversals.

The northern sweeps move from local x −12 to +48 relative to North Cream, at y 3 aiming at (x + 4, 3, 0). At z +14 the shops mostly back onto the map boundary. Draws stayed at 79.1 and FPS went from 27.39 to 26.99. At z −10 looking into town the mean fell from 2,756.8 to 2,114.4 draws and 331,009 to 277,499 primitives. FPS changed from 14.78 to 14.74 with opposite trends in the two orders. All sampled RGB pairs matched exactly on both routes.

[West Workshop sweep](../verification/workshop-rear-sweep.jpg) moves from x −12 to +12 at y 3 and z −10 aiming at (x + 1, 3, 0). Mean draws fell from 6,268.4 to 3,620.4 and primitives from 721,007 to 474,501. Across 196 frames per state, mean frame time fell from 136.47 to 104.08 ms, equivalent to 7.33 → 9.61 FPS. Both orders improved (6.89 → 8.94 and 7.83 → 10.38 FPS). Seven of nine camera positions matched exactly across both pairs. At frames 0 and 42 the first pair differed by five and nine pixels respectively around a distant tram. Inspection showed no missing wall or terrace. This is a local software rendering result, with no Windows or hardware benchmark.

The headless building test compares all eight corners of each expanded box with the merged plaster vertices and checks for opaque materials and clear upper terraces. All 123 occluders passed.

## Courtyard trial

Rejected two additional boxes inset 18 cm inside the timber houses at western_courtyard_homes. The street camera moved from local x −12 to +12 in half-metre steps at y 2.1 and z −9, looking toward x + 1 at z 0. Nine paired street views matched pixel for pixel in both orders.

Over 196 frames per state on Linux llvmpipe, mean draws fell from 1,475 to 1,291 and primitives from 251,928 to 227,844. Mean frame time rose from 60.11 to 66.96 ms and median from 57.54 to 66.77 ms. Both orders slowed down (16.42 to 15.37 FPS and 16.85 to 14.53 FPS). Keep the existing plaster boxes and leave the timber houses unchanged.
