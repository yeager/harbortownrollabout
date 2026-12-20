# Refuse bin lid • local AMD review

The [CMT wheeled bin](https://www.cmt.co.uk/240-litre-wheelie-bin-heavy-duty-hdpe) and [Builders Merchant replacement lid](https://buildersmerchant.com/products/replacement-wheelie-bin-lid-240-litre) informed the overhanging molded edge and raised grip. The game retains the 720 mm width, front edge and three stream colors. Reducing the rear overhang by 12 mm gives a 628 mm depth and keeps the lid clear of the walls at full tilt.

Bob formed a tapered shell, three ramped ribs and an open grip. Blender 5.3.1 cleaned, triangulated and UV unwrapped the solid. Export the selected mesh from RefuseLid.blend as OBJ with -Z forward, Y up, normals and UVs, no materials. Godot assigns the stream finish. Blender QA passed with 174 triangles, one island and no UV overlap. The sole ground warning (-11 mm) is intentional because the pivot is on the axle. The two underside braces and pivot sleeves remain separate.

In the running game the front corners catch a continuous bevel highlight, the grip stays open and the ribs remain readable from the street. The [closed close-up](../verification/refuse-lid-close.png) and [open-lid view](../verification/refuse-lid-open.png) show the cover and both retained braces. Matched X11 views with pinned Godot NG a1e61e917 on AMD Raphael, one frame per view, showed the following totals.

| View | Draws before / after | Primitives before / after |
|---|---:|---:|
| Close | 1130 / 1111 | 182110 / 182014 |
| Street | 7383 / 7340 | 2294849 / 2296323 |
| Open | 1627 / 1599 | 234537 / 235107 |

The nine replaced boxes used 108 triangles, so full-detail geometry increased by 66 triangles per cover. No FPS conclusion. Whole-bin review remains open.

Headless tests passed for refuse_route.gd (--fixed-fps 30) and bin_audio.gd (default timing). The first prototype touched the wall in the route clearance test. The shorter rear overhang and raised underside resolved this with the original test unchanged.
