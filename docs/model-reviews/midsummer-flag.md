# Midsummer flag

The original cloth began 15 mm from the centre of a 25 mm staff, leaving a 2.5 mm gap. The intersecting yellow boxes also raised the cross above the cloth. The [Svenska Lottakåren flag photograph](https://www.svenskalottakaren.se/lottakarer/katrineholm-ostra-vingakers-lottakar/events/svenska-flaggans-dag-med-fanborg-i-ostra) guided the continuous coloured surface and shallow folds. The 480 × 300 mm span and 60 mm bands follow the existing game flag. Its hoist now overlaps the staff by 0.5 mm.

![Original and revised flag, oblique view, original and revised summer day, revised summer night](images/midsummer-flag.jpg)

The first draft used linear glTF vertex colours, which looked dark in OpenGL Compatibility. The final GLB embeds an 8 × 4 sRGB palette. Godot reads #1264a0 and #f5c638 on a single surface. The median blue in a near-view patch changed from (47, 62, 127) to (58, 151, 206), close to the original (58, 158, 213). Yellow changed from (255, 198, 37) to (255, 241, 83), close to the original (255, 247, 86). Fold angles alter the lighting.

The folds are static and mainly visible up close. The wreaths still sway. A single UV-mapped mesh uses one material with the same palette on both sides. Triangle count rises from 36 to 128 while the three cloth meshes become one. No frame timing or Windows check was performed.

## Reproduction

Run `blender -b --factory-startup --python-exit-code 1 -P tools/build_midsummer_flag.py` with [Bob](https://github.com/Bndrwe/bob) 0.1.5 and Blender 5.3.1. This reads `tools/midsummer_flag.pipe` and writes `source_blender/MidsummerFlag.blend` and `environment/midsummer_flag.glb`. A separate rebuild matched the GLB byte for byte. Blender game QA passed with no warnings on Cloth. Solid and wire views were reviewed.

In an isolated archive of dfa3b771 with fresh absolute XDG data, cache and config directories, run `godot-ng --headless --import` then `godot-ng --headless --script res://tests/weather_transition.gd`. Revision a1e61e917 passed the season, collision and wreath checks. X11 captures used the running town with summer and zero snow, a camera near the flag and a wider street view by day and night.
