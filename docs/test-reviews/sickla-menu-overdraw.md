# Sickla Udde menu overdraw

The main scene disables processing and 3D while the separate district viewport covers the window. The root menu CanvasLayer still submits its controls. Hide that layer on entry and restore its previous visibility before restoring button focus. Keep the district controls in their separate layer.

## Comparison

Linux AMD integrated Radeon, pinned NG 26443087b, GL Compatibility, 960 × 600, 2× MSAA in the district, Weston GL kiosk and Xwayland. Launch the full game with fresh XDG paths. After opening Sickla Udde, alternate game.ui.visible between false, true and false. Wait six frames and the post-draw signal after each change. Sample RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME. With canal TIME fixed at 1.0 in a private shader copy, two visits each produced 57, 138 and 57 draws. The final visible and hidden overview PNGs were byte-identical.

With the animated canal, replay 480 cart transforms sampled every eight 60 Hz simulation steps. The endpoint produced 139 draws with the menu and 58 without it in both warm-ups and all four measured passes. Both views saved 81 draws at the sampled endpoints. This applies to the district opened from the game menu. Standalone district benchmarks omit the menu.

No FPS estimate. The first run exceeded the 25-second monitoring window. A reverse preflight failed. With monitoring extended to 40 seconds, unrelated CPU use reached 0.50 cores against the 0.25 limit. Repeat both orders with complete coverage when the host is quiet.

## Regression coverage

Run tests/sickla_udde.gd graphically. Check menu visibility, keyboard focus and the previous 3D setting after both Escape and clicking close. Exercise the overview, entrance, walking and cart presets on both visits. Run tests/sickla_cart.gd and tests/sickla_walk.gd separately for movement.
