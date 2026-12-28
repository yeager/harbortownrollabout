# Motorboat berth rendering

The [bench panel review](../model-reviews/special-fleet.md#motorboat-bench-panels) found a close-up cost on llvmpipe. This experiment leaves those panels enabled on both sides and measures a separate potential saving on the rest of the boat. The earlier merged fittings experiment lost imported detail levels. Here each mesh keeps its original levels, transforms and shadow flags.

## Reproduce

Use the pinned Godot NG from the game root. Give each invocation its own fresh absolute XDG data, cache and configuration paths. Run the graphical commands with a display and compare the same actual viewport size.

```sh
godot-4.8 --headless --script res://tests/motorboat_shells.gd
godot-4.8 --audio-driver Dummy --rendering-method gl_compatibility --resolution 960x760 --windowed --script res://tools/motorboat_berth_cost.gd
godot-4.8 --audio-driver Dummy --rendering-method gl_compatibility --resolution 960x760 --windowed --script res://tools/motorboat_berth_cost.gd -- --reverse
```

Append `-- --images` to the first graphical command to write six pairs under the isolated user directory. Use `-- --seats --images` for the original ivory shells and the current upholstered version. Image capture runs separately from timing in the checked-in tool. Each LOAD record contains view index, variant (0 original, 1 candidate), total frame draws and mean milliseconds per frame over 12 frames. There are 14 warmup frames per view, four settling frames per block and four blocks per variant in ABBA BAAB order. Reverse swaps A and B.

## Coverage

The exported GLB has 159 closed base surfaces and three open hull surfaces by directed edge pairing and signed volume. The headless check independently matches these totals after Godot import. These checks cover base triangle lists. They cannot rule out every intersection, reversed subcomponent or lower-detail defect.

At runtime the test replaces 152 opaque double-sided standard material slots with ten shared backface-culled copies. It excludes the open hull, material overrides and custom shaders. The seat mode instead switches only the two seat shell overrides. That mode wrote 12 PNGs with a visible difference in each pair.

## Measurement

Linux Godot NG 26443087b Compatibility, llvmpipe on eight workers, 960 × 760, paused simulation, 80 m far plane. The first run used the prototype with image capture after each measured block. The reverse run used the checked-in tool without captures. Compare the variants within each run. Concurrent CPU load and the different capture schedules limit small timing comparisons. Cycling mode still showed daylight.

| View | First original / culled ms | Reverse original / culled ms | Draws first / reverse | Changed pixels in first pair |
| --- | --- | --- | --- | --- |
| Day stern | 84.50 / 83.09 | 144.19 / 121.06 | 2273 / 2273 | 1 |
| Day overview | 65.58 / 61.74 | 64.51 / 82.73 | 895 / 895 | 2 |
| Day side | 109.19 / 107.89 | 97.37 / 94.23 | 710 / 710 | 6 |
| Cycling stern | 84.15 / 79.28 | 76.80 / 73.87 | 2297 / 2298 | 1 |
| Cycling overview | 55.37 / 56.58 | 58.74 / 58.11 | 895 / 896 | 3 |
| Cycling side | 101.71 / 94.66 | 108.46 / 107.34 | 809 / 838 | 6 |

Changed pixels count any RGB channel difference in the last saved pair per view. No visible missing parts in the six comparisons. Draw counts matched between variants within each run. Both close angles improved in both orders, but the reverse day stern original varied from 87.88 to 197.95 ms per block and both overviews changed direction. Leave runtime materials unchanged. Retest on idle hardware with the same capture policy in both orders before applying culling. This does not establish a reduction in the panel shader cost.
