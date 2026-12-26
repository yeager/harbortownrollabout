# Road-rail maintenance truck verification

The generic maintenance truck starts on a dedicated test track. Align with the rails, stop, and press Q or controller LB to deploy the guide wheels. Drive to the far end, reverse to the apron and retract the wheels to finish.

## Verification

- The pinned Godot NG driven test passed deployment, forward and reverse inspection, retraction, one-time reward and save restoration.
- The model probe measured the full mesh bounds with steering and gear at several positions. The collision hull includes the mirrors and deployed flanges.
- The rails and sleepers are batched into fixed surfaces.
- AMD OpenGL captures showed the road-mode truck and deployed rail gear on the test track. The menu thumbnail is from the in-game view.
- Workplace selection, fresh-process resume for both player profiles and all six translated catalogs are checked.
- The test track is local to this activity. City tram-track traversal and comparative city/Windows frame costs remain unmeasured.

## Graphical batching comparison

The AMD OpenGL view reported 15,541 visible draws with individual rail meshes and 15,481 with the authored batches. The track region differed at two pixels in the captured pair. Other city objects were animated during capture, so the full-frame images are not an exact comparison. This is a draw-count result. Frame-time and Windows gains remain unverified.

Reproduce with `tests/road_rail_render_benchmark.gd` using a graphical renderer and an absolute output directory after `--`.
