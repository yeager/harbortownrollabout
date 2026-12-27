# Sickla Udde menu overdraw

The main scene disables processing and 3D while the separate district viewport covers the window. The root menu CanvasLayer still submits its controls. Hide that layer on entry and restore its previous visibility before restoring button focus. Keep the district controls in their separate layer.

## Comparison

Linux AMD integrated Radeon, pinned NG 26443087b, GL Compatibility, 960 × 600, 2× MSAA in the district, Weston GL kiosk and Xwayland. Launch the full game with fresh XDG paths. After opening Sickla Udde, alternate game.ui.visible between false, true and false. Wait six frames and the post-draw signal after each change. Sample RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME. With canal TIME fixed at 1.0 in a private shader copy, two visits each produced 57, 138 and 57 draws. The final visible and hidden overview PNGs were byte-identical.

With the animated canal, replay 480 cart transforms sampled every eight 60 Hz simulation steps. The endpoint produced 139 draws with the menu and 58 without it in both warm-ups and all four measured passes. Both views saved 81 draws at the sampled endpoints. This applies to the district opened from the game menu. Standalone district benchmarks omit the menu.

## Excluded runs

The first run exceeded the 25-second monitoring window. A reverse preflight failed. With monitoring extended to 40 seconds, unrelated CPU use reached 0.50 cores against the 0.25 limit. A later reverse run exceeded the limit at second 37 and was excluded in full.

## Guarded full-game rendering replay at 5898cd15

Use a fresh game and XDG directories per series. Open the district from the menu, select the cart, disable its district physics loop and precompute the 480 transforms above using full throttle with no manual steering. Replay body transforms and the cockpit camera, keeping the final wheel and arm pose fixed. Only toggle game.ui.visible between passes. A draws the covered menu and B hides it. Disable vsync and the frame cap. Warm up once per mode before the measured passes. Start each pass with 30 settling frames at the first pose. Time successive post-draw callbacks over 480 frames. Save the endpoint outside the timed frames.

On the Ryzen 9 9950X3D integrated Radeon, confine Godot to logical CPUs 6–7 and 22–23 and Weston to 14–15 and 30–31. Both accepted series passed the 30-second preflight and 40-second PID guard at the original 0.25-core limit. Both retained focus for every frame, camera position hash 2984047541 and 139 A or 58 B endpoint draws. All eight measured endpoint PNGs matched byte for byte.

| Order | FPS by pass | Elapsed inside live guard | FPS change | Local raw directory under ~/.cache/ht-udde |
| --- | --- | --- | --- | --- |
| A B B A | 84.29, 87.53, 87.05, 84.91 | 24.05 s | +3.18% | drive.WjTH |
| B A A B | 82.22, 71.31, 78.54, 81.63 | 26.40 s | +9.60% | drive.sJ2y |

For 1,920 frames per mode, total frames divided by total frame time rose from 79.37 to 84.52 FPS (+6.49%). Median frame time fell from 12.015 to 11.553 ms, p95 from 18.925 to 14.346 ms and p99 from 20.585 to 17.085 ms. Percentiles use linear interpolation. The reverse series had a slower baseline, so the magnitude varies. These measurements cover Linux rendering in the full-game district viewer at 960 × 600. They exclude driving simulation and establish no Windows or main-city FPS result.

## Regression coverage

Run tests/sickla_udde.gd graphically. Check menu visibility, keyboard focus and the previous 3D setting after both Escape and clicking close. Exercise the overview, entrance, walking and cart presets on both visits. Run tests/sickla_cart.gd and tests/sickla_walk.gd separately for movement.

## Opaque composition trial at 574c5de3

Tested whether the opaque district viewport could avoid blending into the root canvas. Kept the covered menu hidden in both modes. Reused the full-game cart replay above with A as the normal SubViewportContainer and B as a canvas_item ShaderMaterial with blend_disabled and unshaded. No game assets changed. Discarded drive.JTuY after the live guard reached 0.4799 unrelated cores.

Both accepted series passed the 30-second preflight and 40-second live guard on AMD Linux. All passes retained focus and the same pose hash, with 58 endpoint draws. All eight timed endpoint PNGs matched byte for byte.

| Order | FPS by pass | Local directory |
| --- | --- | --- |
| B A A B | 91.38, 92.66, 91.31, 90.82 | drive.ym4n |
| A B B A | 97.91, 94.95, 100.08, 98.85 | drive.ulee |

Across 1,920 frames per mode, A reached 95.07 FPS and B reached 94.17 FPS. The p99 frame time rose from 15.469 to 15.580 ms. Retain normal composition. These are Linux district replay measurements only.
