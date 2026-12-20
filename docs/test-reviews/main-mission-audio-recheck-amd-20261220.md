# Clean-main mission and audio recheck on AMD · 20 December 2026

Both checks used an isolated archive of game main `9e56318b`, pinned Godot NG `a1e61e917` and fresh XDG paths. The active game and engine trees were not used for test imports or modified.

## Kornvik harvest

After import, the full harvest scenario passed headlessly and under X11/OpenGL. The combine boarded, rolled on four wheels, harvested barley and delivered at Kornvik. A separate interrupted run resumed partial harvest, delivered once and allowed a fresh crop after reopening. Axel and Alma kept independent crop progress in one session. The graphical run logged two 349,524-byte GLES3 texture leaks at shutdown, matching the unresolved exit-leak class; it did not fail gameplay. This focused scenario does not prove a full interactive playthrough or Windows behavior.

## Rain driving mix

`tests/rain_drive_mix.gd -- --save-preview` passed with the Dummy audio driver. It captured 151,552 stereo frames before and after the limiter with zero discarded frames. Motor, traffic, rain, radio and splash were active. The before/after limiter RMS was −25.74/−25.78 dBFS and peak −7.08/−7.08 dBFS. Weather audible/muted/restored energy was 1.638/0/2.446. No clipping or measured defect appeared in this captured scenario. The full-delivery listening review remains open.

Local logs: `/home/yeager/.cache/harbortown-mission-9e56318b/{import,full,resume,profiles,graphic}.log` and `/home/yeager/.cache/harbortown-audio-6VUBOu/rain.log`.
