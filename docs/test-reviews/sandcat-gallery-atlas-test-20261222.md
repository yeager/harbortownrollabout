# SandCat gallery atlas test — AMD Linux, 2026-12-22

The existing `tests/sandcat_gallery_locales.gd` expected a retired standalone `sandcat_thumbnail.png`, while the committed menu uses the 1536×1536 six-column atlas. The old test failed on both the unchanged and revised SandCat model. The isolated test change checks SandCat's clipped 256×128 atlas region, centered picture layout, representative sky/vehicle/road pixels, and icon/accessible label/tooltip pairing across seven locales. The extracted tile was inspected visually.

Against isolated exact game main `52c70499` with pinned Godot NG build2 `26443087b`, import, the revised `sandcat_gallery_locales.gd`, `vehicle_gallery_drive.gd -- --vehicle='Foord Sandcat'`, and all six localization catalogs passed. The active dirty checkout was untouched. This is a test correction only; it does not change the SandCat asset, every gallery tile, or Windows performance.

Local evidence: `/home/yeager/.cache/hb-sandcat-gallery-test/`.
