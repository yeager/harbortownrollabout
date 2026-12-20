# Main-menu vehicle location portraits · AMD · 20 December 2026

The menu now uses one ordered 6×12 atlas with 69 distinct 256×128 pictures: 66 road vehicles and the excavator, tram and motorboat activities. All shots are rendered from committed game models and the running town with pinned Godot NG `a1e61e917` under X11/OpenGL on the AMD host. The road vehicles stand on paved streets at 20 boulevard sites, spaced across town; [the capture map](../menu-gallery-capture-map.csv) records every model and position. The excavator is at its worksite, the tram on rails and the boat on water. The atlas SHA-256 is `d5757f3c92f370c1a05e55de7a3b7030a17a65d75fbee2ac5ffb2d14a75ad384`. All 69 tiles have image content and distinct pixel hashes.

![The new pictures in the main menu](../verification/menu-gallery-20261220.png)

## Capture and review

`tools/capture_menu_locations.gd` selects each road model, runs the normal `_refresh_ui()` seating step, hides the menu and transient traffic, and captures a 2:1 crop from the actual viewport size. `tools/capture_menu_extras.gd` captures the three activities in their natural settings. `tools/build_menu_gallery_atlas.gd` packs the 69 resulting PNGs in menu order. `tools/review_menu_gallery.gd` captured the rendered menu above. All scripts use environment variables for output paths.

Every final tile was reviewed individually at menu resolution. Early batches were rejected for wall and foliage occlusion, small subjects, clipped long rigs, a distorted crop, and bridge shots with unproven wheel contact. The final road set moved bridge subjects to ground-level streets. High-resolution checks showed that the capture script initially skipped the per-vehicle seating update: the driver in the closed Saav 97 rose through the roof. Calling `_refresh_ui()` after each model change placed the driver below the roof in the before/after render. A high-resolution Aventaro check showed its two occupants seated in an open cockpit. The excavator framing was adjusted to include its boom and tracks. No gameplay seating code changed.

Pinned Godot import and `tests/vehicle_gallery_drive.gd` passed, including 66 road vehicle selections and the three activity launches. `tests/menu_design.gd` passed. The new atlas was also inspected in the rendered menu under X11. These checks cover menu image mapping and this AMD presentation; they do not establish Windows rendering or an FPS gain. Existing non-menu thumbnail files remain for other tools and historical evidence.

Isolated generation and review logs remain under `~/.cache/harbortown-menu-capture/`, `~/.cache/harbor-menu-extras/`, and `~/.cache/harbortown-menu-atlas-candidate/` on this workstation.

## Exact-main export check

Commit `1471a521` was archived into a clean project with fresh XDG paths. Pinned Godot NG imported it, reran the full gallery and menu tests, and exported Linux locally. The exported PCK SHA-256 was `274bc5a1840e7172cea9f90a9ee275419a5753eddeef5555e4763ea7e8c45a65`; the executable SHA-256 was `ec55948e254bec1f41a0644c8d070c8fda3521af67b67439a0abd69244cb0010`. The exported Linux game started under X11/OpenGL and reached the main menu and speedometer checks. No Windows run or FPS measurement was made.
