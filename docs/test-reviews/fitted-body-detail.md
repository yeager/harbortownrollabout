# Mipmaps and levels of detail on fitted bodies

Fitted bodies load from GLB at run time. Godot's editor import adds mipmaps and levels of detail, but run-time loading uploads the decoded image as is and keeps only the full mesh. Parked cars already prepare their own 1024 px textures and LODs. The driven car, the shared patrol car, both helicopters and the four museum aircraft did not. Each sampled three 2048 px textures without mipmaps.

[fitted_body_detail.gd](../../scripts/fitted_body_detail.gd) registers a glTF extension for files in the fitted body folder. It adds mipmaps, shell LODs with the same settings as parked cars, and anisotropic filtering. Plain mipmaps were tried first and blurred the side lettering at 14 to 20 m.

![Patrol and medical helicopter at 20 m, before and after](../verification/fitted-body-mipmaps.jpg)

Left is before, right is after, enlarged from 960 × 760. Most of the speckles on the medical helicopter disappear.

## Measurements

Game `b09ca8db`, Compatibility renderer, Mesa llvmpipe on two cores, switched within one process.

Flicker is the mean change in brightness levels (0 to 255) per quarter pixel of camera rotation, in a crop around the vehicle that includes some background:

| Distance | Patrol helicopter | Medical helicopter |
| --- | --- | --- |
| 14 m | 2.99 → 2.72 | 1.27 → 1.01 |
| 20 m | 3.94 → 3.52 | 1.74 → 1.35 |
| 35 m | 5.41 → 4.63 | 2.80 → 2.11 |
| 60 m | 7.10 → 5.80 | 4.44 → 3.24 |

Frame primitives fell by up to 49,000 in the helicopter and patrol views. Frame time changed by −2.7% to +5.7% across nine software-rendered views, with the increases at 7 m, so no speedup is claimed. That timing used plain mipmaps, without anisotropic filtering. Draw counts did not change.

Loading a body took about 60 to 100 ms longer, and about 200 ms longer for the vacuum truck with its 4096 px texture. This happens at startup for the permanent bodies and when changing vehicle. Mipmaps add a third to the texture memory of these bodies, about 16 MiB each at four bytes per pixel.

## Checks

- `tests/fitted_body_detail.gd` checks ten models and that parked textures stay at 1024 px. It fails when the extension is not registered.
- `tests/vehicle_body_catalog.gd`, `tests/vehicle_panel_stability.gd`, `tests/aviation_museum.gd` and `tests/hospital_helicopter.gd` passed with fitted bodies on the pinned engine.
- `tests/vehicle_gallery_drive.gd -- --local-bodies` drove five fitted bodies. Its parked-car check ran out of its 45 second decoding limit on this machine, with and without the change. Repeat it on the workstation.

## Remaining

No GPU, Windows or exported build has been checked. Look for a longer pause when changing vehicle. These textures are still uncompressed in video memory.
