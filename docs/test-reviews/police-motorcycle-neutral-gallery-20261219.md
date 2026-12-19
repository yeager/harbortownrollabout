# Police motorcycle gallery thumbnail: neutral lettering

The gallery uses `vehicles/police_motorcycle_thumbnail.png` as a fixed image. Its original windscreen contained baked Swedish `POLIS` lettering. The live model is localized through `vehicles/localized_markings.gd`, but changing the locale cannot change pixels in the gallery image.

`tools/render_police_motorcycle_thumbnail.gd` renders the existing `vehicles/police_motorcycle.glb` at 256×128 with the original navy background. It hides only the mesh named `Windscreen POLIS marking`. The model source for that mesh is `tools/build_police_fleet.py`. This leaves the blue and white police livery visible and removes the fixed word. The old thumbnail generator was unavailable, so the new image has a slightly different angle and lighting; visual review confirmed a complete, legible motorcycle at a comparable size.

In two renders from the same new renderer, the version with the marking and the neutral version differ in only 11 pixels at x167–174, y32–35. All 11 marked pixels are white. The negative control with the marking present failed `tests/police_motorcycle_gallery_locales.gd` with `Baked bright lettering returned to the police motorcycle icon` (`/home/yeager/.cache/police-motorcycle-negative.log`). The neutral image passed that test on pinned Godot NG `a1e61e917` with a fresh scenario profile. The test pairs the icon and translated gallery label across Swedish, English, German, Spanish, French, Finnish and Norwegian Bokmål.

Targeted `tests/vehicle_gallery_drive.gd -- --vehicle=Police motorcycle` and `tests/vehicle_localization.gd` both passed against the active project (exit 0, pinned engine, fresh scenario profiles). No `scripts/main.gd` change was needed.

The shared `vehicles/menu_thumbnails.png` atlas still contains baked markings and needs its own source/render strategy; this change covers only the separate police motorcycle icon used by the gallery.
