# Snow groomer workplace verification

The generic tracked groomer starts at a dedicated snow training field. Drive with the usual steering and pedals. Q or controller LB lowers the blade. E or controller A lowers the rear tiller. Groom 90% of the marked field to earn 30 points.

## Verification

- Pinned Godot NG passed the driven grooming route, track pose parity, reward, reset and save restoration test.
- Full workplace selection and fresh-process resume passed for both player profiles.
- All six translated catalogs passed the localization check.
- AMD OpenGL in-game views confirmed the cab, front blade, rear tiller, tracks and worked snow. The menu thumbnail comes from the in-game render.
- Snow coverage and direction are saved together. The shader follows the direction of each pass.

## Isolated track benchmark

`tests/snow_groomer_track_benchmark.gd` compares independent and shared straight-track pose calculation. Across four runs per path, 1,000 updates took 65.8–66.6 ms independently and 39.3–40.6 ms with shared poses. The turning path remains independent. This measures headless pose calculation only. City frame rate and Windows performance remain unmeasured.
