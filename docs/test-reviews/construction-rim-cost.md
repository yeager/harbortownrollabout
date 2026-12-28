# Construction truck steering and small hardware

The shared truck rim retains its radii, rake and transform with 32 × 8 segments instead of 64 × 32. Five mixer fastener families with radii of 6–14 mm use eight sides instead of 24. No distance cutoffs or chassis merges were added.

Linux Godot NG 26443087b, Compatibility, llvmpipe with eight threads, 960 × 760. Seed 74, paused city, telescopic handler cab with a 45 m far plane, then a camera 0.42 m above and 0.48 m behind the nearest construction wheel. Each block used five warmup frames and 16 frames of sinusoidal lateral travel with 4 cm amplitude. A uses the original segment counts and B uses the new counts on ten rims and 114 fasteners. The second run started with the changed scripts.

| View and order | Mean ms A → B | p95 ms A → B | Primitives saved per frame |
|---|---|---|---|
| Yard ABBA BAAB | 59.06 → 57.37 | 65.05 → 59.79 | 31,232 |
| Yard BAAB ABBA | 60.92 → 60.08 | 67.29 → 64.69 | 31,232 |
| Wheel ABBA BAAB | 76.00 → 74.27 | 80.11 → 79.33 | 25,088 |
| Wheel BAAB ABBA | 80.84 → 80.32 | 84.53 → 98.06 | 25,088 |

Both yard screenshot pairs were identical. The wheel close-up showed slight faceting with the hands still on the rim. The second close-up had worse tail latency. These short software runs give no Windows or hardware GPU result.

Construction site, truck seating and steering rake passed. The original mixer hardware test failed its 242-source, 46-group expectation. Building the original and revised mixer and cab scripts side by side yielded 122 sources in 34 groups on both. Wheel lug materials had empty resource names. A visible lug on each of six wheels rotated with the wheel in both versions.

## Wheel assembly audit

The [shared wheel redesign](../model-reviews/civic-fleet.md#construction-truck-wheel-hardware) accounts for the difference. Before chassis instancing, construction_truck_cab.gd replaces each wheel’s ten nuts and ten vent pockets with one two-surface mesh. This removes exactly 120 sources and twelve groups per mixer. Material names are irrelevant to these assemblies.

The revised mixer_hardware_instances test passed on the pinned Linux engine. It checks the 122 remaining sources and 34 groups per mixer, idempotence, source visibility and parenting, and six distinct wheel assemblies per mixer sharing one mesh across both trucks. All twelve rotated without moving their centres during 0.5 m of simulated travel. No runtime change was needed.
