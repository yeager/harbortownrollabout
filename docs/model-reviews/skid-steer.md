# Construction site skid-steer loader

The parked loader stands in front of the eastern timber frame at site coordinates (17.8, −0.02, 4.7). Its bucket faces the street. The model uses a solid obstacle derived from its mesh bounds. The lights, controls and bucket are static.

[Bobcat Europe’s S450 photographs and dimensions](https://www.bobcat.com/eu/en/equipment/loaders/skid-steer-loaders/s450) informed the radial lift arms, cab profile, open bucket, 899 mm wheelbase and 1,250 mm wheel track. The [rear three-quarter photograph](https://machineryline.pl/-/sprzedaz/miniladowarki/Bobcat/S450--24020609233087177700) informed the orange engine door and rear grille. The model uses a simple orange stripe in place of lettering. The mesh bounds measure 3.1805 × 1.5748 × 1.976 m, including the rear louvres and cutting edge.

## Rebuild

Run from the game root with [Bob 0.1.5](https://github.com/Bndrwe/bob/releases/tag/v0.1.5) on PATH and Blender 5.3.1.

~~~sh
blender -b --factory-startup --python-exit-code 1 -P tools/build_skid_steer.py
~~~

The builder evaluates [43 Bob solids](../../tools/skid_steer.pipe), mirrors the right fittings and adds the screen bars, cooling louvres, wheel studs and angled tread blocks. It writes [the Blender source](../../source_blender/SiteLoader.blend) and [the Godot model](../../environment/skid_steer.glb). For the original model, Blender 5.3.1 found no loose vertices or overlapping UV faces in the source or reimported GLB. The mesh had no non-manifold edges or inconsistent winding in either check after merging 6,019 GLB seam vertices in memory for inspection.

## Cab work lights

The original ivory lights merged into a white strip across the cab. The [replacement assembly photograph and twin-bulb specification](https://shop.whitestarmachinery.com/products/right-headlight-assembly-with-bulbs-p-n-7251340) and [dark lamp housing](https://www.duraforce.com/products/7251340-right-headlight-assembly) informed the two tapered pairs of lenses. A graphite visor separates them from the cab opening. The lenses angle down toward the bucket and remain unlit on the parked machine.

The GLB retains one mesh and five material surfaces. Triangles fell from 5,744 to 5,728 and exported vertices from 9,459 to 9,447. File size fell by 480 bytes. No additional light, texture or runtime script was added. Frame rate was not benchmarked.

## In-game review

Godot NG 4.8 build 2 (`26443087b`, X11, AMD OpenGL) showed the two lamp groups from the street and the separate lenses close up. At an oblique angle the narrow divider is harder to see. Side and rear views preserve the cab profile and clearance around the lift arms. The loader still uses a single fixed collision box with the same bounds.

![Daytime front, side, rear and street views and a night view at the construction site](images/skid-steer-work-lights.jpg)

The isolated import and all six headless scenarios passed. `construction_site_open` checked gravel contact, scale, blocked cab and bucket positions, pedestrian clearance and crane lift zones. `construction_site`, `mobile_crane` and `concrete_plant` covered the bulldozer bay, hoist and deliveries. `work_vehicle_yard_access` and `asymmetric_vehicle_clearance` covered vehicle access and contact.

## Cab entry rails and sill

The [Boss Machinery front photograph](https://www.bossmachinery.nl/data/images/vehicles/09_Bobcat_S450_BM3524DSC00059_1_2.JPG) shows narrow rails on the cab pillars and a lowered center in the entrance. The [Al Marwan three-quarter photograph](https://assets.almarwan.com/media/catalog/product/cache/0942b4acbd90da5d18670a76696928f9/2/0/2015_bobcat_s450_skid_steer_loader_front_left_view_1_1.jpg) shows how the rails project from the windshield. The parked loader retains an open cab.

Bob and Blender 5.3.1 built two raked grab rails and a sloped threshold. The assembly checks passed on 43 closed solids before mirroring. The GLB retains one mesh and five materials. Triangles increased from 5,728 to 5,940 and file size from 341,684 to 350,896 bytes. No change to cab height, lights, collision code or textures.

Archived 5d7c57de, Godot NG 26443087b, fresh XDG paths. Import and construction_site_open passed. In [matched X11 OpenGL views](images/skid-steer-entry-rails-20261221.jpg) the right column shows the new sill and handles. The dark rails stand out most clearly at an angle and blend into the posts from directly ahead. Frame rate was not measured.

## Recessed wheel rims

The [Prowler S450 replacement wheel photograph and specification](https://rubbertrack.com/skid-steer-wheels/8-25x16-5-wheels/8-lug/bobcat/s450/bobcat-s450-skid-steer-wheel-8-25x16-5-8-lug-0-41-i-offset/) show an eight-lug pattern and a six-inch center. Each orange rim now has a raised lip, a sloping inner wall and a recessed face with eight studs around a 152 mm hub. The dish depth is an artistic approximation. The original tread, wheel centers and ground clearance are unchanged.

Bob 0.1.5 checked 43 solids before mirroring. Blender 5.3.1 found no loose vertices, degenerate faces, non-manifold edges, inconsistent winding or UV overlaps in the source or reimported GLB. The topology check merged 6,475 GLB seam vertices in memory. The single mesh retains five material surfaces. Triangle count rose from 5,940 to 6,372 and the GLB grew from 350,896 to 371,152 bytes. Frame rate was not measured.

The left column shows archived main at `260500d0`. The right shows the rebuilt wheels in matching AMD X11 OpenGL views with Godot NG `26443087b`. The lip catches sunlight in the side crop and both oblique views. At night the new profile is subtle. Both versions have the same in-game bounding box.

![Original and revised front wheel, front and rear three-quarter views, and night scene](images/skid-steer-rims.jpg)

A second build produced a byte-identical GLB. The isolated import and six scenarios passed with fresh profiles. These covered `construction_site_open`, `construction_site`, `mobile_crane`, `concrete_plant`, `work_vehicle_yard_access` and `asymmetric_vehicle_clearance`.
