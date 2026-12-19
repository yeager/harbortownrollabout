# Striped bicycle courier parcel — 2026-12-19

[Packaging2Buy’s upright label photograph](https://www.packaging2buy.co.uk/images/thumbnails/390/532/detailed/2/this-way-up-adhesive-labels.jpg) shows two red arrows above a horizontal bar. The game uses a wordless variation on each long face to keep the direction legible without adding baked text. The illustration on [page 7 of bpost’s packing guide](https://www.bpost.be/sites/default/files/parcel/Verpakkingsgids_Bedrijven_EN.pdf#page=7) shows tape continuing over the edges of a box. The model uses a single centre strip folded down both ends, retaining the game's two blue stripes.

![Striped parcel carried during the courier mission](../verification/courier-carton-20261219.png)

## Verification

The 380 × 250 × 280 mm carton retains the original side grip targets and three-line address graphic. The rounded corners, continuous blue bands, tape, handling labels and lettering marks are built in Blender. Godot measures 384 × 257 × 290 mm including the applied details. Only the procedural visuals have been replaced. The original courier parent, sound player, basket straps, walking grips and quest transitions remain.

Blender 5.3.1 retains 17 editable parts and exports one mesh with five material surfaces. The 588 triangles comprise the carton (108), two bands and tape (60 each), three labels (44 each), four arrows (24 each), two baselines, one flap line and three address strokes (12 each). This increases geometry over the original nine boxes. Source and GLB Asset QA passed with zero errors and eight/two warnings respectively. Flat arrow caps are triangulated on export. Eight hidden contact pairs occur where the adhesive layers meet or overlap. Reimport also reports vertex splits at seams and zero loose vertices. Random-colour and wireframe sheets were inspected from four angles.

Pinned Godot NG `a1e61e917` imported the candidate in a cache copy with a matching checksum. The headless `carton_audio` test passed parcel and cake pickup, delivery, pause and lid checks. A separate X11 Compatibility run on AMD checked selection, pickup, carrying, transfer to the bicycle, strap visibility and sound alignment. Both palms were within 0.001 mm of their original grip targets. The carried, basket close-up and full bicycle views were inspected. The basket rim partly obscures the lower label after handover. No FPS or Windows claim is made. Local evidence is under `~/.cache/courier-carton19/`.
