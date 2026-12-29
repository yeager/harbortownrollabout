# Shop street wall occlusion

The six standard storefronts and Toy Harbour register two party walls and one rear wall each. The shared building pass insets each box by 18 cm at its edges and halves its 18 cm thickness. Entrances, windows, removable roofs and the hot dog stand remain clear. The headless building test checks the 21 additional opaque boxes and verifies containment against the actual mesh triangles.

## Moving camera comparison

Pinned Linux Godot NG 26443087b, Compatibility, Mesa llvmpipe, eight software threads, Xvfb 960 × 760. Start vehicle 2, pause simulation and hide UI, midday mode 0, 55 degree field of view. Leave existing occlusion enabled and toggle only the 21 new instances. At each pass hold the initial camera for 24 frames, then advance x from −35 to 25 in 1.25 m increments, timing each frame through frame_post_draw. Capture RGB every sixth frame outside the timer.

- [Storefronts](../verification/shop-front.jpg) at (x, 2.7, 34) facing (x + 3, 1.8, 46), far 65 m. On/off/off/on averaged 652/701/701/649 draws. All 18 paired captures matched exactly. Cold startup affected pass one. The final enabled pass took 61.2 ms against 53.7 and 63.9 ms disabled, so a front FPS improvement is unproven.
- [Rear walls](../verification/shop-rear.jpg) at (x, 3, 58) facing (x + 5, 1.8, 46), far 95 m. Off/on/on/off averaged 9,125/7,090/7,057/9,142 draws. First pass peaked at 2.21 seconds. Discard this sequence for FPS estimates.

The initial rear comparison changed one pixel at (206, 354) in both pairs at the first position, with a maximum channel delta of 14. All other rear samples matched. The warmed repeat matched all 18 pairs exactly.

## Warmed rear repeat

After one complete untimed baseline traversal, on/off/off/on passes averaged 171.5/248.6/173.1/95.0 ms. Across 98 frames per state, mean draws fell from 9,130 to 7,096 (22.3%) and primitives from 1.487 million to 1.230 million (17.2%). Throughput measured 4.74 FPS off and 7.50 FPS on. Timing drift between repeats is substantial. The consistent reduction in submitted work is the stronger result. This camera sweep with frozen gameplay does not predict hardware or Windows performance.

[Raw timed samples](shop-walls.csv) exclude the warm-up traversal. Each row records a single frame.
