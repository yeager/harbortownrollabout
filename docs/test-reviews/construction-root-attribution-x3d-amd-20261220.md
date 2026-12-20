# Construction-route root draw attribution on AMD X3D

Clean pushed game main `5c79a571` was archived to `~/.cache/harbortown-new-root-attribution/game`. The pinned Godot NG `a1e61e917` imported it. Only the cache copy of `tools/station_frame_times.gd` gained the prior root-pass diagnostic; the active game and engine were unchanged.

The X11/OpenGL Compatibility safe-thread diagnostic used X3D CPUs `0-7,16-23`, fixed 60 Hz simulation, Performance preset, 130 m view, 75% 3D scale, 24 m sun shadow, no adaptive graphics, no radio and the construction-site avenue route. It held route frame 150 at world X/Z `−288.3932/41.33643`, with focus retained. It selected the 40 direct scene roots with most visible geometry nodes, excluded CPU particles, masked each root's geometry and separately disabled its shadows. Each control was restored and its counters returned exactly; process exited 0.

The held baseline had 13,187 draws, 730,809 visible primitives and 405,807 shadow primitives. Godot's GLES3 shadow draw counter returned zero, so shadow-only draw estimates are the change in total draws when shadow casting alone was disabled. Nonzero net deltas include:

| Direct root | Total draws | Shadow-only draws | Visible primitives | Shadow primitives |
| --- | ---: | ---: | ---: | ---: |
| Tram-generated root | 3,392 | 170 | 322,330 | 19,044 |
| ConstructionSite | 1,667 | 897 | 23,918 | 67,540 |
| MobileCrane | 1,262 | 634 | 39,970 | 41,592 |
| Active EmergencyVehicle | 992 | 480 | 70,088 | 56,618 |
| PavingSite | 777 | 0 | 26,485 | 0 |
| Parked asphalt_paver root | 691 | 0 | 9,952 | 0 |
| Work vehicle yard | 680 | 6 | 40,648 | 72 |

These are separately measured net deltas in one held view, not additive frame costs or FPS measurements. The earlier asphalt-paver parked-batch study accepted 652 source meshes into eight material surfaces and reduced draws in an aimed held view, but it changed 179 pixels even at full LOD bias and timing drift prevented a FPS claim. This new route proves that the parked paver actually submits 691 visible draws at this position; it does not resolve its prior image mismatch. A narrower full-resolution fixed-part batch would need to preserve moving parts and pass near/far driving images before timing. No production change was made. Local Linux evidence does not establish Windows performance.

Private log and archive: `~/.cache/harbortown-new-root-attribution/` (`run.log`, `game/`, `import.log`).
