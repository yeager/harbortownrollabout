# Villa 16 garden birdbath · 21 December 2026

Villa 16 had no individual garden feature, while Villa 12 has a kitchen garden, Villa 14 a bench, and Villa 18 a raised herb bed. A compact stone pedestal birdbath gives its front lawn a distinct focal point. The shallow circular basin, rim, tapered pedestal, and square foot follow the [Nuthurst garden birdbath photograph](https://commons.wikimedia.org/wiki/File:Garden_bird_bath_Nuthurst_West_Sussex_England_01.jpg); the geometry and colours are original game work.

The birdbath stands at Villa 16 local `(-4.75, 0.02, 3.38)` m. Its outer diameter is 0.94 m, overall height about 0.84 m, and foot is 0.38 m square. It is over 2 m left of the 1.28 m entrance path and over 1 m behind the front flower bed. The driveway is on the other side of the house. The feature has no collision shape, matching the existing flower beds and garden bench; pedestrian and vehicle routes remain on the path and driveway.

## Verification

Built in an isolated exact-main archive using pinned Godot NG `4.8.stable_harbortown2`, after a fresh editor import. `tests/suburban_villas.gd` passed its four-lot, path, driveway access and street traffic checks. A local-only graphical placement probe passed world-space assertions and saved a [daylight close view](../verification/villa-16-birdbath-20261221.png). The image shows the bowl clear of the tree and flower bed and the entry path open. This adds five small static mesh instances to Villa 16; a measurable frame-rate change is not claimed.
