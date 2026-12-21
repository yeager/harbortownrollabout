# Venue stair window, 21 December 2026

The owner's private photograph in the [original review](venue-20261220.md) shows the upper glazing extending one bay farther over the stairs than the lower glazing. The [Domixo fixed window](https://www.domixohome.com/products/windows/feature-fixed-window) informed the narrow dark frame. The opening size is an estimate from the photograph.

Run `blender -b --factory-startup --python-exit-code 1 -P tools/build_venue.py` with Blender 5.3.1 and Bob 0.1.5. The wall and frame in `tools/venue_window.bob` are closed solids. The siding stops at the frame and a clear pane fills its 1.30 × 2.15 m opening. All eight facade materials are reused. The facade grew by 52 triangles to 1,572. The sign uses 596, the stylist 4,162, the stations 3,808 and the chairs 528 each, totalling 11,194.

Blender game QA passed on source and reimported GLB with eight and ten warnings respectively. Shared UVs repeat the siding texture and preclude unique light baking. Coincident vertices preserve separate parts and export seams. Hidden opposing faces preserve closed stair solids and movable chair bases. No floating parts or coplanar surface conflicts were reported. Four-angle solid and wireframe checks included a thin wire pass to resolve the frame corners.

Godot NG 26443087b passed `tests/venue.gd` including the upper pane, both solids and 64 exterior approach points. The AMD X11 Compatibility captures share the running city's world at 1280 × 800. Left shows 136b4e0f and right shows the new opening. No performance measurement was made.

![Stair side before and after the gallery window in daylight and at night](../verification/venue-window-20261221.jpg)
