# Sjömacken shopfront · 19 December 2026

The [Domixo commercial entrance](https://domixohome.com/products/doors/aluminium-storefront-entrance) shows [dark aluminium profiles framing a glazed transom](https://domixohome.com/images/doors/commercial-storefront.jpg) and [pulls mounted directly on the stiles](https://domixohome.com/images/doors/commercial-storefront-2.jpg). The game keeps its single door and three display windows. The new bent steel pull sits on two rosettes fixed to the lock stile. The other stile carries three hinges. Each window has a transom, a rebated frame and a sloping sill with a drip edge.

Two meshes grouped by finish replace thirteen separate boxes. Glass, posters, text, lighting, the canopy and the building collision bounds are unchanged. The door remains fixed. No change to frame rate was measured.

## Checks

Rebuild with `blender -b --factory-startup -P tools/build_station_front.py`. The first threshold shared end faces with the jambs. Extending it by 4 mm per side cleared all four overlapping triangle pairs. The final Blender 5.3.1 source passed game QA without warnings. The frames have 484 triangles and the hardware has 612. Reimport of the GLB passed with 441 and 601 duplicate vertices respectively at split seams and no loose vertices. Intersection checks found four connected assemblies, one for each six-part window and one for the thirteen-part entrance. Random-colour and wireframe sheets were inspected from four angles.

An isolated Godot NG a1e61e917 project passed building occlusion and the pump price scenario both with the default pumps and with experimental pump instancing. Eight displays and 24 nozzle prices matched in all seven languages. X11 OpenGL Compatibility captures showed the entrance up close, all three posters in daylight and the lit entrance after dark.

![Sjömacken shopfront and three poster windows in Godot](../verification/station-front-20261219.png)

## Formed entrance awning, 26 December 2026

The earlier storefront capture shows a sharply rectangular yellow slab above the door. A [manufacturer's flat-panel entrance canopy catalogue, page 21](https://sdalu.co.nz/wp-content/uploads/2025/08/2025-2026-Louvre-Catalogue-V2-Seperated-Final-Website.pdf#page=21) informed an original, shallow formed edge. `tools/station_entrance_awning.pipe` reproduces the one-piece `environment/station_entrance_awning.glb` with Bob 1.3.1. Strict evaluation reports one watertight 102-face, 236-triangle part. It replaces the former 12-triangle box at the same 3.00 × 1.23 × 0.14 m bounds and transform. The existing gold finish is kept, and no entrance or collision geometry moves.

Pinned Godot NG imported the GLB and passed `tests/pump_prices.gd`, `tests/world_name_signs.gd`, `tests/charge_audio.gd`, and `tests/car_wash_audio.gd` in an isolated profile. Paired actual-city AMD OpenGL front and oblique views show the folded edge in daylight without obscuring the door or posters; the night edge remains legible. [Control day](../verification/station-awning-control-day-20261226.png), [candidate day](../verification/station-awning-candidate-day-20261226.png), [control night](../verification/station-awning-control-night-20261226.png), and [candidate night](../verification/station-awning-candidate-night-20261226.png) were captured at fixed cameras. Draw calls held at 3,513 front day, 14,753 oblique day, 2,185 front night, and 12,397 oblique night in each pair. The extra 224 mesh triangles appeared as +672 submitted primitives in the day views and +448 at night because the renderer submitted multiple passes. These graphics do not establish whole-game FPS or Windows/macOS rendering; a combined station quality review remains open.
