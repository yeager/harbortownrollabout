# Dax drive-through visibility

The kitchen partition, solid fascia, two side walls and two rear panels now participate in building occlusion. Each has a separate inset box. The counter, sash, front glazing, bag and roof sign remain outside these volumes. The headless building test verifies the six boxes against their actual opaque parents and excludes the opening and frontage. The camera guard and drive-through scenarios passed, including clearance, lighting, ordering and single-charge pickup.

## Daylight comparison

On Linux Godot NG 26443087b Compatibility with eight llvmpipe workers, compare the six boxes disabled, enabled and disabled again. The camera used 55 degrees vertical field of view, a 95 m far limit and a 960 × 760 viewport. Gameplay was paused and UI hidden. Each sweep allowed 20 settling frames on the first view and three at subsequent positions.

[Daylight comparisons, original left](../verification/dax-wall-day.jpg). All fourteen views matched pixel for pixel in all three passes. Total draws were 45,264 / 29,625 / 45,216. The views include both lanes, the order and pickup positions, the terrace, rear corners, two interior positions, an overhead view and two elevated vehicle approaches.

## Camera motion

The timed run alternated full sweeps in ABBA BAAB order. A disabled just the six boxes. Each sweep settled for 20 frames at the first view and four at the other three. Each measurement moved 8 cm right per frame for four frames then back for four. Camera positions are restaurant-local metres. Each aim is (0, 1.68, 0) except pickup which targets (−1, 1.68, 0). Median block means follow.

| View | Position | Disabled ms | Enabled ms | Reduction |
| --- | --- | ---: | ---: | ---: |
| Order | (−11.75, 1.65, −0.4) | 139.16 | 68.26 | 50.9% |
| Pickup | (−1, 1.65, 10.6) | 84.98 | 55.55 | 34.6% |
| Terrace | (0, 2, −13) | 86.95 | 64.31 | 26.0% |
| Elevated side | (−12, 4, 0) | 137.75 | 83.29 | 39.5% |

These measurements isolate the local rendering benefit. They do not predict hardware GPU performance, whole-city FPS or Windows results.

## Open pickup window

[Midnight comparisons, original left](../verification/dax-wall-night.jpg). The second sweep set an order pending, advanced the sash tween by 0.5 seconds and verified the open position and visible bag before capturing. All fourteen views again matched pixel for pixel. Total draws were 24,126 / 8,438 / 24,078.
