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

## Direct light inside the hangar

The roof already blocks high sunlight from behind the hall. On Compatibility, reserve layer 16 for nearby indoor aircraft and exclude that layer from the directional light. Keep ambient light, local lamps and the original materials. Only move ordinary layer-one casters within 21 m of the camera when shadows are fully opaque, enabled and reach at least 45 m with fade starting at 80% or later. This leaves 15 m for the airframe. Restore the original layer outside these conditions. The initial unrestricted experiment changed nine of sixteen images at 12 and 24 m shadow ranges.

On Linux with the integrated Radeon, Godot NG 28e967b39 and the isolated stock museum, compare receiver filtering off and on with the same meshes in memory. Use the display setup above, sun rotation (-44, -36, 0), camera far plane 95 m and no frame cap. The camera offsets and targets in metres relative to each rotated exhibit are below.

| Exhibit | Camera | Target |
| --- | --- | --- |
| DC-3 outside control | -9, 2.4, -11 | -4, 2.3, -4.4 |
| Mosquito | -4.3, 1.3, -5.7 | -1.85, 1.3, -1.7 |
| Mustang | 3.2, 1.35, -7.3 | 0, 1.35, -3.15 |
| Spitfire | -3, -4, -7.5 | 0, 1.3, -2.8 |

After 16 settling frames, move the camera 8 cm per frame along world X and back over an eight-frame cycle. Discard one warm-up pair per site. Compare adjacent blocks in both orders, counting the receiver checks in the enabled timing. Short trials with four pairs of 24 frames per site disagreed (+1.38% and −1.35% wall time). Repeat with eight pairs of 64 frames per site and invert the order for the second run.

| Median paired time change | First run | Reverse order |
| --- | ---: | ---: |
| Three indoor views, GPU | −5.36% | −5.53% |
| Three indoor views, wall | −3.83% | −0.38% |
| Outside control, wall | +3.51% | +7.51% |
| All four views, GPU | −4.40% | −4.66% |
| All four views, wall | −2.61% | +0.18% |

GPU time fell in 44 of 48 indoor pairs. The Mosquito showed the clearest effect at 8.73% and 9.10% less GPU time. Draw counts stayed constant. No aircraft changed layer in the outside control. Its timing variation limits the wall-time conclusion. The first long run needed termination during Wayland shutdown after writing all captures, completing measurements and freeing the scene. The second exited normally. This supports a local GPU benefit only. Citywide FPS and Windows performance remain unverified.

All eight fixed views matched pixel for pixel in each timed run. Eight additional camera positions around the Hurricane were checked at four high rear sun angles with full shadows and two shorter range controls. All 48 image pairs per layout matched exactly with stock and Tripo exhibits. The camera check activated in 32 of 48 pairs in each layout.

The full-city aviation_museum scenario passed on Linux with stock Compatibility on 26443087b, fitted Compatibility on 28e967b39 and stock Forward+ on 28e967b39. The Forward+ check confirmed no indoor group or light mask change.
