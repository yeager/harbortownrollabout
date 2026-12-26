# Traffic footprint reference restored · 2026-12-26

The pinned Godot NG `tests/traffic_projection.gd` failed to parse on current `main`: `expected` had no inferable type because the loaded baseline was dynamic. Its `reference_depth` method was also absent from `tools/traffic_turn_uncached_reference.gd`, so a type annotation alone would still leave the differential test broken.

The test now declares `expected: float`. The frozen reference helper independently projects both vehicle footprints onto their four horizontal basis axes without the game's reused dot products. The active fresh-XDG pinned run completed **8,192/8,192 exact depth matches**, including 3,116 overlapping poses, with the same aggregate sum in all alternating reference/optimized passes. The host was busy, so the printed microsecond measurements are diagnostic only and do not establish an FPS improvement. Baseline and repaired logs: `/home/yeager/.cache/ht-traffic-projection-active/`.
