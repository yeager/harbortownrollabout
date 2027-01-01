# Shadows under the museum roof

The roof and walls already block the high rear sun. In Compatibility, skip shadow casting for the seven indoor aircraft at elevations of at least 35 degrees with positive Z toward the sun. Keep receiving shadows. Restore the original casters as the sun moves out of that sector. The three outdoor aircraft, roof, walls and meshes with other shadow modes keep their settings.

The unconditional trial changed six of 72 views, including large areas at five degrees elevation. The moving sun and doorway make the low-angle check essential. Recheck the sector if the roof, openings, aircraft positions or shadow-casting local lights change.

## Linux measurements

[Four timed views in order](../verification/aviation-shadow-views.jpg). Godot NG 28e967b39, AMD Radeon integrated graphics, Compatibility, 960 × 760, private Weston display, VSync off. The test loaded the game’s museum with four fitted aircraft and 62 eligible meshes in isolation. Use two shadow splits over 45 m, sun rotation (-48, -28, 0) degrees and a 55 degree field of view. Leave the light fixed and compare the normal update with a forced restoration of all original casters.

Each view had two warmup blocks and eight adjacent pairs. Each block settled for 16 frames and repeated the same short lateral camera movement for 32 measured frames. The second run inverted the order. Results are medians of paired percentage reductions.

| Run | Frame time | GPU time | Draw calls | Faster pairs |
| --- | ---: | ---: | ---: | ---: |
| First | 3.44% | 3.63% | 28.23% | 23/32 |
| Inverted | 2.33% | 4.04% | 28.23% | 24/32 |

The first view was 1.70% slower by paired frame time in the inverted run. All four views reduced median paired GPU time in both runs. These results cover the isolated hangar on Linux. City driving and Windows performance remain unmeasured.

## Checks

Both runs matched the original RGB captures at all six camera positions. Another 168 fitted comparisons across eight viewpoints, different sun angles and 12, 24 and 45 m shadow ranges also matched exactly, including controls outside the active sector.

The full-city aviation_museum scenario verified shadow transitions, ten exhibits and walking routes in Compatibility with stock aircraft on 26443087b and 28e967b39, and with fitted aircraft on 28e967b39. The stock Forward+ headless run on 28e967b39 checked that original shadow modes remain intact.

The 96 stock comparisons also matched with 118 eligible meshes. The memory guard stopped the first capture after two complete lighting sets. The remaining ten sets ran in a fresh process.
