# Quay restaurant furniture

Compared with 9cd3230d. Six outdoor dining sets use 186 boxes. Share the four plank finishes and one metal frame finish. Submit 13 groups using the existing static mesh helper. The original nodes remain hidden under the same parent. The restaurant entrance, siding, glass, lanterns and indoor seating are separate. No geometry, light, collision or shader changes.

## Checks

On AMD Linux with pinned NG 26443087b, tests/south_quay.gd passed headless and in Compatibility. It checks all 186 unique sources, materials, bounds and visibility. The graphical run also compares every instance transform with its original and verifies the existing seven restaurant lights, 43 light globes, both berths and 15-coin patrol. The graphical equipment_warmup scenario passed. Six 960 × 600 in-game views from both ends and the centre by day and night matched their ungrouped and restored images exactly.

## Moving camera

The private fixture loaded the game, started on foot and paused simulation. The camera travelled 18 m along the terrace from local (−13, 2.4, 9) to (−13, 2.4, −9), looking at (−7.3, 1, 0.62 × camera Z). Each run warmed both modes then measured four blocks of 180 focused frame intervals after 20 settling frames per block. Fresh XDG directories, AMD OpenGL Compatibility at 960 × 600, vsync disabled, Weston and cores 6–7 and 22–23. Require both the 30-second preflight and 40-second live process guard.

The first guarded night ABBA went from 94.94 to 95.24 FPS and the first daylight ABBA from 136.75 to 139.78 FPS. The night endpoint dropped from 1,443 to 1,097 draws with 284,586 primitives. Daylight dropped from 1,513 to 1,167 with 405,622 primitives. The original and grouped endpoints matched exactly in both runs. The reverse-order night run failed the CPU guard and the first daylight reverse order failed preflight. Exclude both.

The accepted daylight BAAB used production groups and restored a separate material per original in control blocks. The earlier ABBA built the same groups in the live test scene. The reverse order improved from 116.49 to 119.64 FPS, with identical endpoint images and draw counts matching ABBA. Its p99 worsened from 11.82 to 12.28 ms. Across 1,440 measured daylight frames the pooled rates were 125.81 and 128.92 FPS (+2.48%). Pooled p95 fell from 10.78 to 10.35 ms and p99 from 11.81 to 11.55 ms. The two runs had different baseline rates. Only compare within each order or pool equal frame counts. This measures a moving camera with simulation paused. Night performance remains inconclusive. No whole-city or Windows performance claim.
