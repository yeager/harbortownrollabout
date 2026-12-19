# Render pair lifetime probe on the AMD workstation — 2026-12-19

The previously drafted 80-phase probe was run locally on X11 with the pinned Godot NG `a1e61e917` and the private, unpromoted pairing-reuse candidate. Both exited 0 and reported `PAIRING_LIFETIME_OK phases=80 backend=X11`. All 80 full-image SHA-256 digests matched between builds. The overlap image was inspected: the mesh is magenta from the red and blue lights, as expected. The sequence also checks removal, hide/show, freeing and replacement of both lights and meshes over four cycles.

The prior controlled driving comparison in the migration handover measured ABBA frame medians of 22.89 / 22.99 / 22.90 / 23.28 ms. Thus the added image check strengthens correctness evidence but provides no new frame-rate evidence. The candidate remains unpromoted; neither the pinned engine nor game defaults changed. Linux results do not establish Windows RTX performance.

Private logs, images and JSON: `~/.cache/harbortown-pairing-20261219`. Source probe: `Harbortown-migration-20261219/evidence/pairing_lifetime_probe.gd`. The game working tree's pre-existing changes were preserved.
