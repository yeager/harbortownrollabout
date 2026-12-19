# Sjömacken shopfront · 19 December 2026

The [Domixo commercial entrance](https://domixohome.com/products/doors/aluminium-storefront-entrance) shows [dark aluminium profiles framing a glazed transom](https://domixohome.com/images/doors/commercial-storefront.jpg) and [pulls mounted directly on the stiles](https://domixohome.com/images/doors/commercial-storefront-2.jpg). The game keeps its single door and three display windows. The new bent steel pull sits on two rosettes fixed to the lock stile. The other stile carries three hinges. Each window has a transom, a rebated frame and a sloping sill with a drip edge.

Two meshes grouped by finish replace thirteen separate boxes. Glass, posters, text, lighting, the canopy and the building collision bounds are unchanged. The door remains fixed. No change to frame rate was measured.

## Checks

Rebuild with `blender -b --factory-startup -P tools/build_station_front.py`. The first threshold shared end faces with the jambs. Extending it by 4 mm per side cleared all four overlapping triangle pairs. The final Blender 5.3.1 source passed game QA without warnings. The frames have 484 triangles and the hardware has 612. Reimport of the GLB passed with 441 and 601 duplicate vertices respectively at split seams and no loose vertices. Intersection checks found four connected assemblies, one for each six-part window and one for the thirteen-part entrance. Random-colour and wireframe sheets were inspected from four angles.

An isolated Godot NG a1e61e917 project passed building occlusion and the pump price scenario both with the default pumps and with experimental pump instancing. Eight displays and 24 nozzle prices matched in all seven languages. X11 OpenGL Compatibility captures showed the entrance up close, all three posters in daylight and the lit entrance after dark.

![Sjömacken shopfront and three poster windows in Godot](../verification/station-front-20261219.png)
