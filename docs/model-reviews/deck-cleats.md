# Marina deck cleats and lines

[Before and after](../verification/deck-cleats.jpg) shows the bow, both stern corners and the view from the quay. The old bow line ended in a metal block. Both stern lines entered the hull 20 mm below deck level.

Each of the seven boats now carries three scaled copies of the [galvanised dock cleat](dock-cleat-20261219.md). The [Practical Sailor photographs](https://www.practical-sailor.com/safety-seamanship/how-to-cleat-your-lines-properly) informed the lead beneath the horns. The modeled attachment is a closed eye around both feet. The [buoy end](buoy-loops.md) still passes through the ring. The braid follows the length of the curve.

Bob checked the runtime mesh buffers. Each fitting has 760 metal and 368 rope triangles. After welding seams within one micrometre, Blender found no open edges, self-intersections in the rope or intersections between the loop and the metal. The metal assembly includes overlapping cast and fastener parts.

Across 3,480 steps at 60 Hz the lowest line centres above the deck before clearing its edge were 42.5 mm at the bow and 32.0 and 34.7 mm at the stern. This leaves about 16 mm beneath the lowest stern rope. The passenger test checks deck seating, line endpoints and stern clearance while the boats move.

The provisional score is 65/100. The join to the standing line is visible up close. The splice lacks a chafe guard and the material has no local wear or compression where the rope bears on the metal.

## Rendering cost

Two shared batches draw all three fittings on each boat. Beyond 32 m with a 2 m margin one batch draws three simplified silhouettes. Each includes the point where its rope ends.

Godot NG 26443087b ran in Linux Compatibility mode with llvmpipe. The graphical check read back all 63 instance transforms. Six matched views at 7.5 seconds used 0–14 fewer draws and 11,340–19,276 more primitives than the previous four-box bow fitting.

The isolated seven-boat test alternated old and new hardware in two opposite orders, with six settling frames and 36 measured frames per block. Median frame time increased in both runs at 9 and 20 m. At 45 m the results differed by order. At 75 m draws fell from 28 to seven and the two medians fell from 1.39 to 0.70 ms and from 1.35 to 1.01 ms.

In the paused city, switching from full detail to simplified fittings saved 10 draws and 11,420 primitives at 35 m and seven draws and 7,994 primitives at 55 m. Median frame time over four six-frame blocks changed from 171.86 to 170.03 ms and from 145.50 to 150.55 ms respectively. These mixed results do not establish an overall frame rate gain or predict Windows performance.
