# Bakery rendering investigation

A local 120-frame drive used the pinned Godot NG on Linux, AMD Radeon Renoir, X11 and Compatibility rendering at 960 x 600. VSync was disabled. The performance preset, evening rain, 11 traffic vehicles and no radio were used.

The recorded median frame time was 39.42 ms, p95 67.23 ms and maximum 151.78 ms. Game-update CPU wall time had a median of 7.95 ms and p95 of 9.24 ms. Median rendering counts were 6,103 draw calls and 973,054 primitives. This is a local reference measurement without a matched before/after optimization. It does not characterize Windows or RTX 4060 performance.

A separate draw-group investigation stopped at frame 30 near (-32.05, -0.02, 2.48). Its initial baseline was 5,819 draw calls. Temporarily hiding groups reduced calls by the following amounts:

| Group | Draw-call reduction |
| --- | ---: |
| Imported geometry | 1,322 |
| Parked vehicles | 1,022 |
| People | 866 |
| Traffic | 635 |
| World BoxMesh objects | 564 |

These group measurements are not additive or direct frame-time savings. The diagnostic exited with status 1 because its restoration consistency check did not fully pass. Primitive counts changed during the sequence, including around animated geometry. Repeat with frozen animation and stable counters before using these results to approve a geometry change.

The earlier Xvfb attempt selected llvmpipe and was deliberately stopped. The normal desktop X11 display selected the Radeon hardware successfully. Future local hardware measurements should check the reported adapter before proceeding.
