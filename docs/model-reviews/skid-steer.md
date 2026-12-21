# Construction site skid-steer loader

The parked loader stands in front of the eastern timber frame at site coordinates (17.8, −0.02, 4.7). Its bucket faces the street. The model uses a solid obstacle derived from its mesh bounds. The lights, controls and bucket are static.

[Bobcat Europe’s S450 photographs and dimensions](https://www.bobcat.com/eu/en/equipment/loaders/skid-steer-loaders/s450) informed the radial lift arms, cab profile, open bucket, 899 mm wheelbase and 1,250 mm wheel track. The [rear three-quarter photograph](https://machineryline.pl/-/sprzedaz/miniladowarki/Bobcat/S450--24020609233087177700) informed the orange engine door and rear grille. The model uses a simple orange stripe in place of lettering. The mesh bounds measure 3.1805 × 1.5748 × 1.976 m, including the rear louvres and cutting edge.

## Rebuild

Run from the game root with [Bob 0.1.5](https://github.com/Bndrwe/bob/releases/tag/v0.1.5) on PATH and Blender 5.3.1.

~~~sh
blender -b --factory-startup --python-exit-code 1 -P tools/build_skid_steer.py
~~~

The builder evaluates [41 Bob solids](../../tools/skid_steer.pipe), mirrors the right fittings and adds the screen bars, cooling louvres, wheel studs and angled tread blocks. It writes [the Blender source](../../source_blender/SiteLoader.blend) and [the Godot model](../../environment/skid_steer.glb). Blender 5.3.1 found no loose vertices or overlapping UV faces in the source or reimported GLB. The mesh had no non-manifold edges or inconsistent winding in either check after merging 6,019 GLB seam vertices in memory for inspection.

## Cab work lights

The original ivory lights merged into a white strip across the cab. The [replacement assembly photograph and twin-bulb specification](https://shop.whitestarmachinery.com/products/right-headlight-assembly-with-bulbs-p-n-7251340) and [dark lamp housing](https://www.duraforce.com/products/7251340-right-headlight-assembly) informed the two tapered pairs of lenses. A graphite visor separates them from the cab opening. The lenses angle down toward the bucket and remain unlit on the parked machine.

The GLB retains one mesh and five material surfaces. Triangles fell from 5,744 to 5,728 and exported vertices from 9,459 to 9,447. File size fell by 480 bytes. No additional light, texture or runtime script was added. Frame rate was not benchmarked.

## In-game review

Godot NG 4.8 build 2 (`26443087b`, X11, AMD OpenGL) showed the two lamp groups from the street and the separate lenses close up. At an oblique angle the narrow divider is harder to see. Side and rear views preserve the cab profile and clearance around the lift arms. The loader still uses a single fixed collision box with the same bounds.

![Daytime front, side, rear and street views and a night view at the construction site](images/skid-steer-work-lights.jpg)

The isolated import and all six headless scenarios passed. `construction_site_open` checked gravel contact, scale, blocked cab and bucket positions, pedestrian clearance and crane lift zones. `construction_site`, `mobile_crane` and `concrete_plant` covered the bulldozer bay, hoist and deliveries. `work_vehicle_yard_access` and `asymmetric_vehicle_clearance` covered vehicle access and contact.
