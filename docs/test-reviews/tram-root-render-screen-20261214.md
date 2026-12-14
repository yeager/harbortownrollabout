# Tram root render screen — 2026-12-14

The current game at `bed5aed50` was inspected with the pinned Godot NG 4.8 stable1 build (`a1e61e917`), using a fresh `XDG_DATA_HOME`. Cache-only probes were run from the project root and did not modify the game. The held fuel-station overview used Compatibility/OpenGL at 960×600 on the local Radeon, daylight, with simulation time held.

## Root inventory

The tram root has 3,396 `MeshInstance3D` descendants. Two active full-length trains account for 1,412 each. Six other child groups account for 1,815 mesh descendants, including road cars and their fixtures. Direct root meshes are much fewer: 56 grooved rail chunks, 28 grass chunks, 15 curved road connections, 4 inner sidewalks, 57 generated unnamed meshes and several single crossings. Contact-wire, mast, footing, anchor and insulator parts already use `MultiMeshInstance3D` in spatial chunks.

Hiding the entire root for a held baseline changed 14,091 to 13,079 draw calls and 1,194,192 to 1,010,574 primitives. Frame medians were 20.696/21.112 ms visible and 20.132/19.884 ms hidden in alternating blocks. This is attribution only: removing the tram is not a proposed game change.

## Individual trains

| Held state | Draw calls | Primitives | Median frame time, two blocks |
| --- | ---: | ---: | --- |
| Both visible | 15,312 | 1,242,736 | Train A baseline 25.874/20.939 ms; train B baseline 24.160/21.377 ms |
| Train A hidden | 14,950 | 1,209,015 | 21.425/24.926 ms |
| Train B hidden | 14,928 | 1,206,493 | 24.820/24.749 ms |

Each active train contributes roughly 360–380 draw calls and 34–36 thousand primitives in this view. The whole-frame medians drift by several milliseconds across blocks, so hiding either train does not establish a stable speedup. The train visibility experiment also changes the scene and cannot be adopted as-is. The existing experimental seat instancing remains off by default because earlier live-driving evidence was inconclusive.

Next step: inspect visible materials and draw surfaces within the full-length train at several camera distances, then test a reversible quality-preserving grouping under the actual driving route. Preserve both trains, doors, passengers and night lighting. Windows RTX 4060 performance remains unmeasured without a capture from that machine.
