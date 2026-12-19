# Dax pickup window · 19 December 2026

The [Quikserv horizontal slider](https://covenantsecurityequipment.com/products/wendys-u-s-drive-thru-slider-windows) and its [front view](https://covenantsecurityequipment.com/cdn/shop/files/quikserv-self-closing-slider-bronze_512x470.png?v=1776920128) show dark framing, a metal header cover and a handle on the moving stile. Dax uses a mirrored layout to keep the serving side on the left. The existing glass material is applied to both leaves.

The left pane moves 1.012 m along the outer track in 0.42 seconds when the order is placed. Pickup or reset closes it. A change of state interrupts the current motion so an earlier order cannot reopen the window after reset. The bag rests on the rolled enamel shelf, in front of the pull. Its lower edge meets the surface at 1.175 m. Payment, stock, traffic and order locations are unchanged.

## Checks

Rebuild with `blender -b --factory-startup -P tools/build_dax_window.py`. Blender 5.3.1 game QA passed for the source and GLB. The track and jambs have 128 triangles, each sash 64, the pull 108, the shelf 40 and the header cover 20. Both files report ten hidden face pairs per sash where the posts rest on the track. Those contacts keep each frame closed and separate from the rail. The shelf extends 90 mm below the assembly origin at counter height. Export also splits vertices at UV and shading seams. No loose vertices, UV overlap or overlapping same-facing surfaces were reported. Four random-colour and wireframe angles were inspected.

An isolated Godot NG a1e61e917 project passed `tests/dax_drive_through.gd` with gamepad and tablet controls. The scenario interrupts a half-open movement, checks that the pull clears the bag, verifies both endpoints and then tests the route, lighting, ordering and single payment at pickup. The X11 OpenGL Compatibility run captured closed and open daylight views and an open night view. Closing again left the bag hidden and the pane back at its starting point.

![Dax pickup window open at night](../verification/dax-window-20261219.png)
