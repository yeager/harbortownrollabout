# Building occlusion coverage and far-plane regression — 2026-12-12

The optional building-occlusion setting located procedural cores by exact node name. Godot renames same-name siblings, so only one of five townhouses and one of two tower cores were found. Construction now retains references to these seven static cores. Together with the 15 imported shells, the setting creates 22 occluders instead of 17. Graphics defaults, renderer choice and performance-preset behavior are unchanged.

## Game verification

- A pre-edit cache-only constructor trace counted five townhouses / two tower cores, but exact-name lookup found one of each.
- New `tests/building_occlusion.gd` passed on Godot 4.8 RC 2: seven registered cores, five renamed siblings, 22 resulting occluders, one per procedural core. Every occluder corner lies inside every oriented face plane of its actual convex source mesh, including imported bevels. This establishes containment rather than just overlap with a mesh AABB.
- Existing `tests/graphics_quality.gd` passed renderer filtering, preference persistence, reset and adaptive controls. Headless editor import and actionlint passed. The new structural scenario is in the package CI list. No player-facing text changed.
- Actual Compatibility / Radeon Renoir capture completed 160/160 focused samples in two held views, four blocks per view, at 960×600, dry daylight, scale 1, native LOD 1, AA off and sun shadow range 45 m. Overview median frame time was 30.7575 ms off / 22.3865 ms on, draw calls 15,828 / 11,547 and primitives 1,313,782 / 851,406. Close-pump values were 45.6395 / 44.279 ms, 24,377 / 23,251 calls and 2,453,048 / 2,271,532 primitives. These on/off captures measure the feature as a whole; the extra five cores were not isolated. This is a short held-scene observation under host memory pressure, not a live-driving or Windows RTX result.
- The first longer attempt timed out after one view; its partial CSV was excluded from completed-run results. A separate frozen group/triangle experiment had zero image differences in its own setup, but this did not prove fidelity in the controlled benchmark view. Repeating the exact benchmark setup reproduced a 490-pixel missing roof/chimney region in the overview and zero differences in the close view. Images and enlarged local crops were inspected. No default activation was justified.

## Standalone engine reproduction

The affected roof belongs to SuburbanVillas / Villa 18 near the far plane. A separate two-box scene reproduces the problem without game assets and with its only occluder behind the camera. The red corner box is at (13,0,-19), size (2,2,1), perspective FOV 58°, far plane 20 m. Off/on/off red pixel counts are **2,016 / 0 / 2,016**, while the nearer green box remains **5,776 / 5,776 / 5,776**. Orthographic red counts remain **1,332 / 1,332 / 1,332**. The first corner-box attempt at x=10 remained visible: it fell inside the engine's 5% padding. Moving to x=13 exercises the actual failing range.

The committed standalone [probe](../../tools/occlusion_far_plane_probe.gd) supports `--expect-rc2-bug`, `--expect-fixed` and optional `--output-dir=/absolute/path`. Run it graphically with isolated scenario data:

```sh
python3 tools/run_godot_scenario.py --timeout 45 -- godot-4.8 --path . --rendering-method gl_compatibility --script res://tools/occlusion_far_plane_probe.gd -- --expect-rc2-bug
```

The exact RC2 [ray generator](https://github.com/godotengine/godot/blob/5ba7e0ac415f3c73859c42241a0c4c174f7d29a1/modules/raycast/raycast_occlusion_cull.cpp) normalizes perspective rays and adjusts their near distance by the forward dot product, while their far limit stays at the constant far distance plus 5%. The [HZ test](https://github.com/godotengine/godot/blob/5ba7e0ac415f3c73859c42241a0c4c174f7d29a1/servers/rendering/renderer_scene_occlusion_cull.h) compares radial object distance against this buffer. A diagonal object inside the projection's far plane can therefore be rejected even when the ray hits no occluder.

A local candidate engine patch (`godot-4.8-rc2-occlusion-far-plane.patch` in the native-build cache) applies the matching perspective conversion to the far ray limit. It passes `git apply --check` against the immutable RC2 source. **It is not yet a verified engine fix.** A separate local template-debug test build is compiling with path overrides enabled and two build jobs; it must pass `--expect-fixed`, the game image comparisons and relevant scenarios before adoption. The installed workstation engine and all published packages remain unchanged. The unverified native patch is retained locally until its engine build is checked. No upstream issue or PR was submitted.

[Godot's occlusion documentation](https://docs.godotengine.org/en/latest/tutorials/3d/occlusion_culling.html) describes CPU occluder rasterization and the need for conservative geometry and measurement. The actual engine APIs above were exercised on installed RC2; latest documentation alone was not treated as proof.

Evidence is local in `~/.cache/harbortown-tests/`: `occluder-core-inventory-20261212.log`, `building-occlusion-{structure,settings,import}-20261212.log`, `building-occlusion-complete-gl-20261212/`, `occluder-group-exact-gl-20261212/`, `occlusion-roof-ray-scaled-20261212.log` and `occlusion-far-plane-public-probe-20261212{.log,/}`. Native source, provenance manifest and build log are under `godot-occlusion-native-20261212/`. Raw captures and source/build artifacts are not packaged.
