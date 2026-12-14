# Moving traffic render setup screen — 2026-12-14

The pinned Godot NG 4.8 stable1 build (`a1e61e917`) ran a cache-only diagnostic from the current game source at `334cdd57f`. Fresh user data, Compatibility/OpenGL, local Radeon Renoir, 960×600, dry daylight, V-Sync and frame cap off. The city callback and physics were held; all 11 ordinary traffic actors received the same small repeating local translation in every measured block. Each block used 30 settling frames and 80 measurements. This isolates repeated render-instance movement and visibility in one process. It is not a normal-drive FPS benchmark.

| State | Frame median, blocks A/B | Draw calls | Primitives | Renderer setup CPU median, blocks A/B |
| --- | ---: | ---: | ---: | ---: |
| All 11 traffic models visible | 31.906 / 30.207 ms | 15,312 | 1,242,756 | 4.764 / 4.654 ms |
| Same actors moving, models hidden | 23.183 / 22.667 ms | 13,759 | 1,146,484 | 0.310 / 0.334 ms |

The first trial alternated visible/hidden/hidden/visible. Only `item.model.visible` changed; the actors kept the same transforms. A difference of about 4.3 ms in renderer setup is repeatable within this held scene. Hiding traffic is diagnostic only and unacceptable gameplay.

A second alternating trial used exact imported geometry and native LOD identity to group opaque graphite/brushed-metal hardware in three traffic models. The A-tractor yielded 128 sources into 37 groups, ambulance 107 into 25, and fire engine 68 into 20. Both model states kept every vehicle visible. Their local parent relationships were retained, as in the earlier [hardware screen](traffic-hardware-instancing-screen-20261214.md).

| State | Frame median, blocks A/B | Draw calls | Primitives | Renderer setup CPU median, blocks A/B |
| --- | ---: | ---: | ---: | ---: |
| Original hardware | 32.494 / 30.120 ms | 15,340 | 1,239,264 | 4.415 / 4.178 ms |
| Instanced hardware | 30.586 / 30.750 ms | 15,292 | 1,238,882 | 3.966 / 3.955 ms |

Grouping reduced setup by roughly 0.2–0.5 ms and removed 48 visible draw calls, but total frame medians drift. This does not justify activating the candidate as a general performance fix. The much larger visible/hidden difference needs a quality-preserving method affecting more dynamic instances, with actual route, night, light and Windows RTX checks. A whole-car geometry merge could change LOD/culling and is not approved by these measurements.

Cache-only scripts/logs: `~/.cache/harbortown-tests/traffic-motion-{render,instances}-cost.gd` and `/tmp/traffic-motion-{render,instances}-cost.log`. No game or engine code changed in these trials. The ongoing v0.3.5 release remains a draft.
