# Freight dialogue capture on AMD · 20 December 2026

An isolated `git archive` of game main `bb2d8f8e` ran with pinned Godot NG `a1e61e917` under X11, OpenGL Compatibility and a fresh XDG profile. A temporary copy of `tests/freight_delivery.gd` recorded the Master bus with `AudioEffectRecord` and waited six seconds after each spoken instruction while radio and traffic remained on. The three stops, receipts, and Swedish, German and French instructions passed. A first run against shared user data failed at stop 0; a fresh profile passed, confirming test-data contamination. The graphical run logged no warnings, errors or context loss, but its process lingered after the success line and was stopped after writing the WAV.

The private stereo PCM16 recording is 74.025 s at 44.1 kHz, with overall peak -1.87 dBFS and RMS -24.89 dBFS. These levels cannot establish whether words are masked. Audio preview was unavailable in this session, so no listening judgment or mix adjustment was made. The test teleports between stops; the open worklist item still calls for a naturally driven full delivery and an exact audible masking point.

Private evidence and reusable temporary harness: `~/.cache/harbortown-freight-audio-1220/README.md`, `freight-graph.log`, `freight-mix.wav`, and `project/tests/freight_delivery.gd`. The active dirty worktree was untouched by the capture.
