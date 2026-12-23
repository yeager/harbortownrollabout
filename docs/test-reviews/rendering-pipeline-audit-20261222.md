# Rendering pipeline and existing material audit — 2026-12-22

The upgrade scope includes previously made models. This audit establishes actual capabilities and defects; it does not approve the whole scene as AAA or 99/100. Product quality defaults remain unchanged.

## Rendering

The pinned Godot NG build 2 is `26443087bfe952f18f84f3a1973f9c3bd2ad66eb`. The project already uses HDR panorama-based sky reflections, filmic tone mapping and restrained bloom. The visible procedural sky and the panorama used for the reflection cubemap are different shader branches. Diffuse ambient lighting currently uses a fixed color, with day/night energy control.

A clean 12-image software-rendered probe compared COLOR versus full SKY diffuse ambient at road and harbor views, by day/night and with a sky-only overcast uniform. Full SKY brightens daylight paving, grass and facades enough to require photometric calibration; it is not accepted as a default improvement. The overcast variant did not change the full weather/sun state. There is no hardware timing or full-weather acceptance from this probe. SKY also does not solve indoor light leakage or local indirect transport. Raw evidence: `/home/yeager/.cache/ht-diffuse-ibl-25f3114a/`.

| Feature | Verified implementation boundary | Remaining work |
| --- | --- | --- |
| HDR image-based lighting | Existing weather/day-night reflection cubemap; GLES3 supports sky diffuse sampling | Calibrate diffuse response and review actual full weather/interiors |
| Contact shading | Forward+ SSAO is exposed; pinned GLES3 also implements depth-only S4AO | Private opt-in GLES3 trial, defaults off; preserve separate SSR/SSIL/Mobile gates |
| Reflections | Sky specular and selected analytic water reflections; SSR is Forward+ only | Author suitable local probes/update budgets where needed; screen-space and analytic methods are approximations |
| Atmospheric depth | No environment fog configured; GLES3 regular fog exists | Calibrated depth/height fog and visibility checks; volumetric fog remains renderer-gated |
| Tone mapping / bloom | SDR Filmic and glow; HDR path capability checks and AgX compatibility | Day/night color and output-device acceptance |
| Temporal AA | Forward+ TAA, disabled when a temporal upscaler supplies history | Keep GL fallback and avoid duplicate temporal filtering |
| Velocity motion blur | No game effect; Forward+ compositor can request velocity | Implement true velocity/disocclusion/camera-cut handling, UI exclusion and user control; no all-renderer support claim |

Pinned GLES3 SSAO multiplies the whole linearized post color after glow, so it can also darken direct light and emissions. It must not be presented as physically separated ambient contact lighting. The trial needs thin-edge/glass/water/glow/interior and moving-game checks before hardware timing or UI adoption.

Source anchors: `environment/daylight.gdshader`, `scripts/main.gd::_build_world/_update_daylight`, `scripts/graphics_quality.gd`, `scripts/graphics_hdr.gd`; exact pinned engine `drivers/gles3/shaders/scene.glsl:2568–2632`, `drivers/gles3/shaders/effects/post.glsl:132–167`, `drivers/gles3/shaders/s4ao_inc.glsl`, `drivers/gles3/rasterizer_scene_gles3.cpp:3122–3276`, and `servers/rendering/renderer_rd/forward_clustered/render_forward_clustered.cpp` compositor/velocity paths. The engine working tree is not the capability authority.

## Existing models

The fleet survey covers 94 vehicle GLBs, six associated imported fitments and 88 installed actor roots, including actual menu selection of all 77 road IDs. The source/import audit records 38 GLBs with detail enabled, five with standard normal maps, one with a detail normal and one with a roughness map; these sets overlap. Shader-internal maps require separate inspection, and occupant clothing must not inflate vehicle material coverage. The shared importer mostly applies tiled detail albedo, with selective fabric normals. These counts establish uneven coverage, not that every smooth surface needs noise or maps.

A concrete defect affects all ten everyday cars: tyres and alloy rims share the interior/running-gear scalar material (metallic 0.11, roughness 0.46). The first private PBR pilot targets wheel surfaces on road IDs 66 and 73. It preserves one surface, pivots, steering and distant LODs, with explicit rubber/alloy UV regions and two shared original normal/roughness-metal maps. Visual, dirt/wash, traffic, memory/sharing and frame-cost acceptance remain open. No pilot assets are in this commit. Fleet asset/importer files are unchanged between the surveyed `192e953a` base and published `80f14f5f`.

Private source data and inspected reference links: `/home/yeager/.cache/ht-fleet-materials-192/proposal.md`. The next material review must retain those reference links with delivered assets. Full building, character and prop coverage remains part of the [scene-wide standard](../rendering-standard.md).

A later private Pinna wheel pilot under `/home/yeager/.cache/ht-wheel-pbr-pilot/` has UV-zoned rubber/alloy normal and packed metallic-roughness textures. The first map pass was incomplete. A v2 Blender render showed an unacceptable dark angular ring; v3 corrected it using original vertex colors but a whole-model re-export added tangents and changed vertex packing on other meshes. The v4 private patch copies only the new wheel accessors/material/textures into the original GLB. The eight mesh and all node definitions match the original except the wheel primitive; four wheels still share one 860-polygon mesh and one material surface. File size is 815,568 versus 750,852 bytes (+64,716), and pinned Godot NG imports the asset. Matched Blender daylight/night wheel renders show a clean rubber/rim boundary. A pinned Compatibility isolated viewer confirms the normal, roughness and metallic maps import. Its later matched day/night captures use the game's actual EXR sky shader, ambient, Filmic/glow and sun settings: the rim becomes legible with sky reflections, while the matte tyre is darker than the original at night. This is **not a delivered PBR upgrade**. Full-city day/night/wet and moving-wheel views, texture filtering, saved/parked/traffic behavior, and matched frame/memory cost remain required before changing the game asset. The viewer and v4 patcher are private; no original model was overwritten. Blender and Bob were available; no Astra 6.3 executable was found.

Previously rejected generic roughness noise on the bakery canopy, Mobile renderer switching, shadow removal/atlas reduction and universal glow removal are not repeated. Their existing reviews remain the acceptance record. Additional post effects are not an established fix for the measured opaque/draw-preparation bottleneck. All timing acceptance remains platform-specific.
