# Driver roof clearance audit — 2026-12-21

Source: game main `387aa510`, extracted with `git archive` into an isolated copy. Engine: pinned Godot NG build2 `26443087bfe952f18f84f3a1973f9c3bd2ad66eb` (`4.8.stable_harbortown2`). No active game files were changed.

`tests/vehicle_occupancy.gd` passed 132 player road selections plus special activities and autonomous vehicles. This test checks driver visibility and attachment; it does not measure roof clearance.

A temporary probe first compared head and roof bounding boxes. Those boxes include pillars or low parts of combined cabin meshes and produced false overlap flags. The probe then interpolated actual roof triangle heights at the face/hair bounding box center and four corners. Minimum sampled vertical clearance, in centimeters:

| Vehicle | Axel | Alma |
| --- | ---: | ---: |
| Police car | 7.3 | 7.3 |
| City bus | 50.7 | 61.6 |
| Volva HT-6 police SUV | 6.8 | 16.9 |
| Fait Multum | 6.1 | 6.3 |
| Road marking truck | 10.8 | 14.7 |
| Lamborgini Aventaro | 10.5 | 10.6 |
| Volva Flakväx 6×2 | 10.8 | 14.7 |

Graphical checks of [the police SUV](../verification/roof-audit-police-suv-20261221.png) and [Fait Multum](../verification/roof-audit-multum-20261221.png) show the seated driver's head below the roof. A second head visible behind the Multum roof belongs to the separate `ParkVisitor` pedestrian at world position `(-17.997, 1.675, 6.42)`; the on-foot player avatar was hidden. It is not a second driver or roof penetration.

This focused sample does not establish clearance for every vehicle, every driver pose, or every roof point. The triangle check samples five positions and uses face/hair bounding boxes. It did not find a confirmed protruding head in the seven vehicles checked. Linux checks do not establish Windows rendering behavior.

Temporary reproducibility artifacts remain in `~/.cache/driver-roof-audit-387/`: `game/tests/tmp_roof_probe.gd`, `game/tests/tmp_roof_capture.gd`, `occupancy.log`, `probe5.log`, `capture-gui.log`, and `head-trace4.log`.
