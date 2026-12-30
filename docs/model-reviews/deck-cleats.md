# Marina deck cleats and lines

[Before and after](../verification/deck-cleats.jpg) shows the bow, both stern corners and the view from the quay. The old bow line ended in a metal block. Both stern lines entered the hull 20 mm below deck level.

Each of the seven boats now carries three scaled copies of the [galvanised dock cleat](dock-cleat-20261219.md). The [Practical Sailor photographs](https://www.practical-sailor.com/safety-seamanship/how-to-cleat-your-lines-properly) informed the lead beneath the horns. The modeled attachment is a closed eye around both feet. The [buoy end](buoy-loops.md) still passes through the ring. The braid follows the length of the curve.

Bob checked the runtime mesh buffers. Each fitting has 760 metal and 368 rope triangles. After welding seams within one micrometre, Blender found no open edges, self-intersections in the rope or intersections between the loop and the metal. The metal assembly includes overlapping cast and fastener parts.

Before the pontoon revision below, across 3,480 steps at 60 Hz the lowest line centres above the deck before clearing its edge were 42.5 mm at the bow and 32.0 and 34.7 mm at the stern. This leaves about 16 mm beneath the lowest stern rope. The passenger test checks deck seating, line endpoints and stern clearance while the boats move.

The provisional score is 65/100. The join to the standing line is visible up close. The splice lacks a chafe guard and the material has no local wear or compression where the rope bears on the metal.

## Rendering cost

Two shared batches draw all three fittings on each boat. Beyond 32 m with a 2 m margin one batch draws three simplified silhouettes. Each includes the point where its rope ends.

Godot NG 26443087b ran in Linux Compatibility mode with llvmpipe. The graphical check read back all 63 instance transforms. Six matched views at 7.5 seconds used 0–14 fewer draws and 11,340–19,276 more primitives than the previous four-box bow fitting.

The isolated seven-boat test alternated old and new hardware in two opposite orders, with six settling frames and 36 measured frames per block. Median frame time increased in both runs at 9 and 20 m. At 45 m the results differed by order. At 75 m draws fell from 28 to seven and the two medians fell from 1.39 to 0.70 ms and from 1.35 to 1.01 ms.

In the paused city, switching from full detail to simplified fittings saved 10 draws and 11,420 primitives at 35 m and seven draws and 7,994 primitives at 55 m. Median frame time over four six-frame blocks changed from 171.86 to 170.03 ms and from 145.50 to 150.55 ms respectively. These mixed results do not establish an overall frame rate gain or predict Windows performance.

## Pontoon ends

[Matched views](../verification/pontoon-eyes.jpg) show the old metal-bar termination on the left and the closed eye on the right. All 14 shore fittings reuse the deck loop at full scale. The [Naos Yachts cleat photograph](https://naosyachts.com/basic-sailing-knots) provided a reference for the rope lead and clearance beneath the horns. The game uses an eye over the two feet, without the crossed turns of a cleat hitch. Visible splice seams and the simple dry metal finish limit the provisional rating to 65/100.

Moving the shore ends closer to the water made one stern line graze the transom in a wake. The final stern fittings sit 7 mm farther aft with the eyes angled toward the pontoon. The imported plate vertices stay at least 4.9 mm inside the transom and 17 mm inside the pontoon edge. Fitting centres stay at least 300 mm from the joints between pontoon sections.

A 58-second run at 60 Hz checked both stern lines on each boat. Projecting each segment perpendicular to the deck edge gave minimum centre distances of 20.60 mm at the transom and 50.05 mm at the pontoon. After allowing for the 16 mm rope radius, the minimum margins were 4.6 mm and 34 mm respectively.

Godot NG 26443087b read back 14 sets of cleat, eye and distant silhouette transforms in Compatibility mode. The same 58 wave samples checked the endpoints on both sides and the boat and shore clearances. The old 14 static anchor nodes are now fixed positions. The detailed shore hardware and eyes use two shared batches. A single batch replaces them at 48 m from the centre of the 32 m pontoon, with a 2 m margin.

Two isolated Linux llvmpipe runs compared 14 individual cleats and loops with the batched version in opposite orders. Each used four timed blocks of 36 frames per variant after six settling frames per block. At 9 m, batching drew more offscreen fittings and increased frame time in both runs. At 20 m the medians improved from 2.59 to 2.28 ms and from 2.83 to 2.20 ms. At 35 m the first run slowed and the second was nearly unchanged. At 55 and 75 m the simplified batch reduced 28 draws to one and lowered frame time by 30–54%.

Five matched city views compared the previous unlooped fittings with this revision. Draws fell by 6–23 and primitives increased by 8,454–12,684. Single 18-frame samples were mixed, with two faster views and three slower ones. Some tests ran concurrently. This supports a reduction in draw calls, with overall gameplay FPS and Windows performance still unverified.
