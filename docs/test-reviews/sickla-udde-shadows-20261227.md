# Sickla Udde shadow comparison

Starting from eaa524b2, collect the perimeter, plinth and roof meshes for the 18 procedural buildings before generating windows and balconies. Draw their combined silhouette only in shadow passes. Leave the custom entrance and its building unchanged. The main view retains detailed meshes. Small trim and balcony shadows can disappear. The GLB grows by 307,516 bytes. A repeated build matched byte for byte.

## Guarded orbit

Pinned NG 26443087b on AMD Linux, Radeon integrated graphics, Compatibility GL, 960 × 600, 2× MSAA, vsync off, private Weston GL kiosk and Xwayland. The isolated district scene used fresh XDG paths per series. Both modes shared the same imported asset in one process per series. A hides the caster and restores original shadows. B enables the shadow-only mesh and disables the 18 detailed casters. Two full warm-up passes preceded each series. Each pass sets the camera to look at the district centre from offset (−97, 225, 129) rotated around up by frame × 0.001 radians. Discard frames −30 through −1 and time frames 0 through 479 between post-draw callbacks. The animated canal remains active.

The affinity launcher confined the game to CPUs 6–7 and 22–23. Both series passed 30-second preflight and 25-second live PID checks at the unchanged 0.25-core threshold. Measurement lasted 11.10 and 10.79 seconds within the respective live gates. All passes retained 480 focused frames, camera hash 2167685290 and 71 A or 50 B endpoint draws.

| Sequence | Mean FPS by pass | p95 milliseconds by pass |
| --- | --- | --- |
| A B B A | 183.16, 189.31, 202.27, 188.02 | 7.71, 8.96, 7.29, 7.70 |
| B A A B | 197.86, 192.96, 191.86, 198.83 | 7.15, 7.22, 7.33, 7.11 |

Across 1,920 frames per mode, total frames divided by elapsed time rose from 188.92 to 196.95 FPS (+4.25%). Median frame time fell from 4.706 to 4.423 ms and p95 from 7.569 to 7.288 ms. Pooled p99 worsened from 8.499 to 9.331 ms. Monitor long frames before extending this approach elsewhere. A shorter 120-frame pilot without the viewer's MSAA setting had mixed pair results. Failed host gates were excluded. Local raw series under ~/.cache/ht-udde are drive.WzJ8 and drive.bSAB. Percentiles use linear interpolation of raw times, correcting the pilot logger's fixed index.

## Visual checks

With canal animation frozen, nine of ten 960 × 600 viewpoints matched pixel for pixel, including both entrance angles. In the overview 51 pixels changed by more than ten channel levels, maximum difference 32. The northern balcony view rose from 154,348 to 158,636 reported primitives because the combined caster has a larger bounding box. The overview fell from 554,980 to 291,986. The live menu test checks all 18 shadow flags, the detailed building, the shared caster, both camera presets and return via keyboard and mouse. Results concern this district viewer only. Driving, Windows and macOS performance remain unmeasured.

## Follow-up at e2c9fffc

Keep the visible geometry unchanged. In a separate build, use quad_segs=4 for the inset roof buffer and 2 for the plinth buffer only when constructing the 18 shadow shells. Of 26 GLB meshes only Block silhouettes had different index or attribute buffers. Do not apply this to visible geometry. The broader pilot changed 6,166 overview pixels by more than ten channel levels and increased overview primitives by 33,712.

Run the locked engine with fresh absolute XDG directories, an empty XDG_DATA_HOME and the separately imported candidate scene.

```sh
godot-4.8 --rendering-method gl_compatibility --resolution 960x600 --windowed --fixed-fps 60 --script res://tests/sickla_shadow_views.gd -- "$candidate_scn"
```

The test holds canal animation constant, samples ten cart views six simulated seconds apart, then the entrance and overview. Each view produces PNGs named VIEW-PHASE in XDG_DATA_HOME. Compare phase 0 against 1 for the candidate. Phase 2 must match phase 0 byte for byte after restoring the caster. VIEW log rows give view, phase, draw calls and primitives.

All 12 restorations passed on AMD Linux. The first 11 views matched the candidate exactly. In the overview 67 pixels differed by more than ten levels in any channel, maximum 21. Draw counts matched. Cart views saved 17,048 to 25,572 primitives. The entrance saved 25,572 and the overview 8,524. These are geometry counts. The earlier timing pilot lacks a guarded reverse series and predates the steering change. That pilot was excluded from the full-game comparison below.

## Full-game shadow comparison at 7f651a4f

Repeat the [full-game rendering replay](sickla-menu-overdraw.md) with the menu hidden throughout. Swap only the Block silhouettes mesh between A (original) and B (coarser shadow arcs) before each pass. The 30-second preflight and 40-second live guard passed in both orders. All passes retained 480 focused frames, camera position hash 2984047541 and 58 endpoint draws. Endpoint primitives fell from 247,986 to 230,938. All eight endpoint PNGs matched byte for byte.

| Order | FPS by pass | Elapsed inside live guard | FPS change | Local directory under ~/.cache/ht-udde |
| --- | --- | --- | --- | --- |
| A B B A | 81.60, 82.43, 83.02, 82.85 | 25.06 s | +0.61% | drive.5lpa |
| B A A B | 89.74, 89.52, 89.00, 89.64 | 23.12 s | +0.49% | drive.HekQ |

Across 1,920 frames per mode, pooled throughput rose from 85.59 to 86.07 FPS (+0.55%). Median frame time fell from 11.179 to 11.114 ms, p95 from 14.189 to 14.124 ms and p99 from 18.012 to 17.318 ms. Per-series p99 changed from 19.03 to 18.95 ms and from 15.65 to 16.66 ms respectively. The small mean gain appeared in both orders, with mixed tail behaviour. This Linux rendering replay excludes driving logic and does not establish a Windows or main-city gain.

The revised generator reproduced the candidate byte for byte and reduced the GLB by 170,480 bytes. Road and walking collision files matched the originals. After importing the lighter asset, the twelve-view check with the old scene as the alternate reproduced the same pixel differences. Both full-game menu round trips, cart, walking, bridge and localization checks passed.
