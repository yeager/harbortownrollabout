# Venue timber cladding, 21 December 2026

The [original review](venue-20261220.md) records the owner's private night photograph. The horizontal siding follows that reference. [Corell Hikari Dark Night](https://www.corell.ie/hikari-yakisugi-cladding/) informed the dark finish and subtle grain. No photograph is embedded.

The fascia, corner posts and walls share 180 mm courses, with a shaded joint and a lighter upper edge. The Blender builder generates a 256 × 256 colour map and packs it into the editable source and GLB. The plain strip at the top keeps horizontal surfaces and gallery cupboards free of painted joints. Godot embeds the texture uncompressed. The GLB grew from 620,948 to 656,744 bytes. The facade retains eight material surfaces and 1,520 triangles. The full assembly retains 11,142 triangles including both chairs. No FPS or draw-call measurement was made.

Rebuild with Blender 5.3.1 and Bob 0.1.5 using `blender -b --factory-startup --python-exit-code 1 -P tools/build_venue.py`. Blender game QA passed for the source and GLB reimport with eight and ten warnings respectively. Shared texture coordinates deliberately overlap and are unsuitable for unique light baking. Existing coincident vertices at component joins and export seams and hidden opposing faces on the stair and chair bases retain separate editable solids. Four-angle solid and wireframe checks included a thinner wire pass to resolve exaggerated corners.

Pinned Godot NG 26443087b passed `tests/venue.gd`, including the imported timber texture, both solids and 64 approach points. The AMD X11 Compatibility captures use a 1280 × 800 viewport sharing the running city's world. Left shows b03765c8 and right shows the updated material. The joints are clearest on the side wall in daylight.

![Daylight frontage, side wall and night frontage before and after the timber change](../verification/venue-timber-20261221.jpg)
