# Station drive draw attribution

Game 9dbc868e, local Godot NG 26443087b, Linux Xvfb 960 × 600, Compatibility on Mesa llvmpipe with ten workers. Use a fresh absolute XDG data, cache and config directory per launch. Run sequentially. Concurrent runs timed out under memory pressure and were discarded.

```sh
godot-4.8 --rendering-method gl_compatibility --resolution 640x400 --windowed --script res://tools/start_draw_inventory.gd -- --drive-steps=360 --day
```

Omit --day for midnight. Omit --drive-steps to stay at the start. The game resized the window to 960 × 600. After 60 initial steps both drives held throttle for 360 steps at 60 Hz. Both reached (−54.34659, −0.02, 2.35) with the camera at (−66.84659, 6.73, 2.35). The simulation then paused. The normal chase view shows the police station on the left and parked vehicles on the right.

The pinned GLES3 rasterizer increments the visible draw counter for shadow draws too. Its shadow draw counter stayed zero. The two primitive counters are separate. See drivers/gles3/rasterizer_scene_gles3.cpp at the pinned revision. For each of the ten largest frustum candidate groups and the player, hide geometry by clearing its layers and then restore them. Accept only exact restoration of the global draw and primitive counts and both root primitive counters. Twenty additional settling frames eliminated early counter drift in the daytime run.

All 11 groups restored exactly in both completed runs. The whole frame used 22,124 daytime and 15,196 midnight draws. Root visible primitives held at 1,880,245. Shadow primitives fell from 577,172 to 88,114.

| Group | Day draws | Night draws | Visible primitives both | Day shadow primitives | Night shadow primitives |
| --- | ---: | ---: | ---: | ---: | ---: |
| Police station | 2361 | 1183 | 95075 | 95015 | 0 |
| Parked rally coupe | 1550 | 778 | 32515 | 32515 | 0 |
| Parked city bus | 1481 | 743 | 36178 | 36206 | 0 |
| Pedestrians | 1030 | 872 | 90267 | 14662 | 0 |
| Procedural MeshInstance3D group | 989 | 957 | 50704 | 920 | 0 |
| Player | 955 | 859 | 72296 | 69646 | 64034 |
| Shop street | 721 | 577 | 120326 | 12600 | 0 |
| Traffic | 648 | 609 | 102746 | 9212 | 0 |
| Procedural Node3D group | 387 | 283 | 52140 | 11068 | 0 |
| Parked ladder truck | 47 | 47 | 2880 | 0 | 0 |
| Parked fire engine | 2 | 2 | 1792 | 0 | 0 |

Counts are net changes when removing each group. They are neither independent timing measurements nor an FPS estimate. The parked bus and rally coupe retain 1,521 draws without shadow primitives at midnight. Inspect repeated opaque parts on those two vehicles before choosing a candidate. Preserve windows, moving parts and independent culling. The [earlier whole-model study](parked-additional-held-20261212.md) showed mixed timings and image differences.

## Parked trim trial

After 360 driving steps, hide the HUD and freeze the simulation. Compare the driving camera and five additional views in daylight and at night. In each view render original, grouped and restored geometry. The temporary probe used parked_vehicle_batch.build in local space separately for 48 bumper intake pieces, 24 rear panel ribs, 20 floor mat ribs and 20 defroster vanes on the parked rally coupe.

The driving view fell from 21,997 to 21,781 draws by day and 15,151 to 15,043 at night with identical pixels and primitive counts. Across the ten other captures eight changed by 4–69 pixels, with a maximum channel difference of 53. One daylight view added 5,848 primitives. All twelve restored frames matched their originals exactly. Reject this combination before moving-camera timing. No FPS gain established.

The bus inspection found only nine matching anti-slip ribs in the largest identical mesh, material and parent group. Leave animated door parts independent. Revisit only with evidence of a larger safe group or a way to retain individual visibility.
