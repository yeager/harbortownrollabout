# Godot engine patches

## RC2 perspective far-plane occlusion

[godot-4.8-rc2-occlusion-far-plane.patch](godot-4.8-rc2-occlusion-far-plane.patch) targets Godot source commit `5ba7e0ac415f3c73859c42241a0c4c174f7d29a1` (4.8 RC 2). Godot is MIT licensed; see the upstream [license](https://github.com/godotengine/godot/blob/5ba7e0ac415f3c73859c42241a0c4c174f7d29a1/LICENSE.txt). The patch is a local engineering artifact, not an installed engine or export template.

Perspective occlusion rays are normalized. The near limit is converted from camera-space depth to radial distance, but the stock far limit stays constant across the image. Its 5% padding cannot cover every diagonal ray. A visible object inside the projection's far plane can therefore disappear. The patch applies the corresponding conversion to the far limit while leaving the orthographic branch intact.

Apply the patch inside a checkout of the exact source commit. The local Linux test build used SCons 4.11.1 with:

```sh
BUILD_NAME=occlusion_test GODOT_VERSION_STATUS=rc2 scons platform=linuxbsd target=template_debug disable_path_overrides=no debug_symbols=no lto=none -j4
```

This produces a runtime test binary with CLI path/script overrides. It does not provide the editor used for F5 development. From the game project, run the standalone graphical probe with that binary:

```sh
python3 tools/run_godot_scenario.py --timeout 45 -- /absolute/path/to/patched-godot --path . --rendering-method gl_compatibility --script res://tools/occlusion_far_plane_probe.gd -- --expect-fixed
```

`--expect-rc2-bug` instead confirms the stock regression. The probe checks the visible corner box, a nearer control object and an orthographic control view. Results apply to the tested Linux/Radeon configuration; other platform builds and the broader performance goal remain unverified. Graphics defaults and published packages have not adopted this patch. See the [verification review](../test-reviews/godot-occlusion-far-plane-fixed-20261212.md).


## Isolated OpenGL light-limit diagnostic

The global `rendering/limits/opengl/max_renderable_lights` limit is separate from the per-object limit. To reproduce it without loading game assets or editing the game's settings, run:

```sh
python3 tools/run_light_capacity_probe.py --capacity 32
python3 tools/run_light_capacity_probe.py --capacity 64
```

The runner creates a temporary project and a fresh scenario profile. An actual Compatibility renderer is required. Forty separately lit tiles produce 32 illuminated tiles at capacity 32 and all 40 at capacity 64 on the tested RC2/Radeon configuration. This diagnoses the limit; it does not recommend a default setting or measure FPS. The parking-night image effect and remaining checks are recorded in the [review](../test-reviews/godot-occlusion-far-plane-fixed-20261212.md#global-light-capacity-successful-64-light-comparison).
