# Corrected road-roller join still rejected

The prior same-material join discarded most per-object BEVEL modifiers: Blender joins meshes before the exporter applies each source object's modifier, retaining only the active object's stack. It also renamed named parts used by `environment/paving_site.gd`, including the wiper spindle, seat and display. The first apply-before-join retry had scene script errors after those names were lost, so its graphical comparison was invalid.

An isolated corrected prototype applied all source modifiers before joining and excluded runtime-named parts. Pinned Godot NG build 2 imported it; a fresh absolute-XDG graphical 120-frame construction drive had zero script errors, 120/120 focus, matching traffic trajectory checksum `1298381367`, and the same effective graphics settings. The endpoint still changed 448 RGB pixels in bbox x675–718, y142–171, on distant construction equipment. One-pair frame medians were 20.64 ms for the earlier control and 20.73 ms for the corrected candidate. This is neither visual parity nor a timing gain. No full A/B/B/A or product patch is justified.

Local evidence: `roller-protected-join.log`, `protected-drive-run.log`, `protected-drive-end.png`, and the previous `run.log`/`end.png` under this cache directory. The active game and engine were untouched. Linux results do not establish Windows performance.
