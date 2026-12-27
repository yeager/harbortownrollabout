# Live tram placement on straight track

Godot NG 26443087b on AMD Linux, baseline 443c7087. The live articulation script checks whether the expected straight distance of 12.1 m falls in the correct search interval by sampling both boundaries. A miss continues through the unchanged interpolation and bisection. The separate legacy model is unaffected.

Compared both ends on both routes every 0.021 m. All 127,060 offsets matched the previous implementation exactly. The independent bisection test passed 7,214 checks. Full-length startup, meetings, road yield and platform alignment passed. A frozen 960 × 600 front-quarter view in Compatibility on llvmpipe produced byte-identical PNGs.

Each headless run used fresh XDG paths. Each block called Articulation.place with Node3D arrays at 5,000 evenly spaced offsets on each of the two live routes. Timing excludes scene startup. A is the baseline and B the candidate.

| Run | ABBA BAAB block times in microseconds | Median reduction |
| --- | --- | --- |
| 1 | 74553 70709 70318 73882 71558 74298 74564 71520 | 4.45% |
| 2 | 76042 72371 73440 80677 76462 85643 76833 73215 | 6.89% |

This saves about 0.33–0.54 microseconds per placement in isolation. City frame rate and Windows performance remain unmeasured.
