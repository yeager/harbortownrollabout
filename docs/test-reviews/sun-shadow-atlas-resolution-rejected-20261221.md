# Directional sun-shadow atlas resolution screen

Exact game main `2a7ec3d0` was archived into isolated control and candidate projects. Pinned Godot NG build 2 defaults `rendering/lights_and_shadows/directional_shadow/size` to 4096 (`servers/rendering/rendering_server.cpp:3697`); project.godot does not override it. No committed review previously measured this setting. The candidate changed only that setting to 2048. The active game and engine were untouched.

Fresh absolute XDG profiles imported and ran one graphical 120-frame construction-site dry-midnight drive per mode at 960×600, OpenGL Compatibility, separate render thread, fixed 60 Hz simulation, Performance preset, 100 m view, 0.75 3D scale, 24 m sun shadows with two splits, adaptive graphics/radio off and equipment warmup. Both runs had 120/120 focus and no script error. Median frame time was 17.03 ms at 4096 versus 15.55 ms at 2048; this one pair does not establish a repeatable gain. The candidate final image changed 31,612 of 576,000 RGB pixels, with changes across the frame's shadowed ground (bbox x0–959, y78–599). The shadow appearance visibly differs. The visible shadow change required broader route timing before considering it as a Performance-preset tradeoff. Linux data do not establish Windows performance.

Raw control/candidate logs, CSVs and endpoint PNGs are in this cache directory.

## Warm-cache A/B/B/A follow-up

Eight additional pinned graphical 120-frame runs used separate fresh absolute XDG profiles, each seeded from the same warmed shader cache. A=4096, B=2048. All retained focus, no script errors, identical within-scene route positions, trajectory checksum and effective quality settings except for the intended atlas resolution. Endpoint PNGs matched within each mode but differed across shadow resolutions. On Construction night, draw/primitives changed with the shadow atlas; on Bakery daylight, they matched.

| Route | A1 | B1 | B2 | A2 | Paired framewise median A−B |
|---|---:|---:|---:|---:|---:|
| Construction dry night | 16.66 | 16.99 | 15.80 | 14.78 | −0.538 / −1.001 ms |
| Bakery daylight | 13.79 | 13.50 | 12.18 | 15.28 | +0.547 / +2.979 ms |

The candidate was slower in both construction pairs. Bakery favored the candidate, but control drift was large, so it does not establish a general gain. Candidate endpoint images changed 31,612 construction pixels and 27,828 Bakery pixels; the shadow softness/edges differ. Reject a default resolution change. No full gameplay gate or product patch was justified. Raw `construction-{a1,b1,b2,a2}` and `bakery-{a1,b1,b2,a2}` folders contain logs, CSVs and PNGs.
