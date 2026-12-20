# Construction site skid-steer loader

The parked loader stands in front of the eastern timber frame at site coordinates (17.8, −0.02, 4.7). Its bucket faces the street. The model uses a solid obstacle derived from its mesh bounds. The lights, controls and bucket are static.

[Bobcat Europe’s S450 photographs and dimensions](https://www.bobcat.com/eu/en/equipment/loaders/skid-steer-loaders/s450) informed the radial lift arms, cab profile, open bucket, 899 mm wheelbase and 1,250 mm wheel track. The [rear three-quarter photograph](https://machineryline.pl/-/sprzedaz/miniladowarki/Bobcat/S450--24020609233087177700) informed the orange engine door and rear grille. The model uses a simple orange stripe in place of lettering. The overall dimensions round to 3.17 × 1.57 × 1.98 m.

## Rebuild

Run from the game root with [Bob 0.1.5](https://github.com/Bndrwe/bob/releases/tag/v0.1.5) on PATH and Blender 5.3.1.

~~~sh
blender -b --factory-startup --python-exit-code 1 -P tools/build_skid_steer.py
~~~

The builder evaluates [40 Bob solids](../../tools/skid_steer.pipe), mirrors the right fittings and adds the screen bars, cooling louvres, wheel studs and angled tread blocks. It writes [the Blender source](../../source_blender/SiteLoader.blend) and [the Godot model](../../environment/skid_steer.glb). The single mesh has 5,744 triangles and five materials. Moving the tread blocks apart and separating the rear surfaces removed coplanar overlaps. Blender game QA passed with no source warnings and no measured UV overlap. GLB reimport reports 4,633 coincident vertices at export seams, with no loose vertices. Random-colour and wireframe sheets were inspected.

## In-game review

The first placement crossed the mobile crane’s beam supports. Moving the loader east left both lift zones clear. X11 inspection on Godot NG a1e61e917 covered the front in daylight and darkness, the rear and the wider yard. The open-site scenario checks scale, gravel contact, crane markings, blocked cab and bucket positions and pedestrian clearance on both sides. The construction scenario covers mixer deliveries, workers, plot access and the bulldozer bay.
