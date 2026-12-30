# South quay bollards and ship lines

[Six comparisons](../verification/quay-bollard-eyes.jpg) show the old circular eyes on the left and the revised fittings on the right. The first four pairs cover all four bollards. The [Ciutadella harbour photograph from Radio Menorca](https://cadenaser.com/baleares/2024/12/27/portsib-obre-la-licitacio-per-a-la-implantacio-del-sistema-delectrificacio-de-vaixells-al-port-exterior-de-ciutadella-radio-menorca/) shows a rope bearing low on the back of a dark cast neck, with the two legs pulling toward the vessel.

The old 68 mm inner radius cut into the neck at a height of 200 mm. The new eye sits 160 mm above the base. Its 111 mm bend radius and 32 mm rope radius give 79 mm of nominal inside clearance from the centre. Two tangents lead to a smaller bend at the splice. Each eye turns toward its own vessel. The shader uses distance along the eye to space the braid. The casing wear band follows the new seat.

The provisional score is **65/100**. Shape scores 75, detail 70, color 70, material 65, likeness 65 and integration 75. The contact geometry, threaded anchors and raised numbers read well at walking distance. The iron is lighter than the painted reference. The braid is uniform, the splice has a visible junction and the rope stays taut through a wake.

## Verification

Bob checked the runtime OBJ exports. Blender checked the four sets of castings, loops and straight lines from the Godot surface buffers. After welding the seams at one micrometre, all twelve parts were closed, with no self-intersections. The rope and loop overlapped at each splice. Neither intersected the iron at rest. Each eye still uses 480 triangles.

The wake scenario checks the inside of each eye in three directions, the nose of the splice and the four distinct connections. It also checks the ends of the moving lines through 420 steps with each of the two motorboats. The south quay scenario covered both berths, night lights and police patrol completion. The graphical equipment warmup passed both lighting checks for the quay rope shader.

## Cost

Baseline 680e636b on Linux with Godot NG 26443087b. The castings and rope eyes now use two shared meshes across the four bollards. The separate materials retain vessel colors and individual wear directions. A headless fixture built all four bollards with the same anchor and text routines in ABBA BAAB order. After eight warmups the median of 20 builds per version fell from 11.78 to 7.64 ms.

A separate Compatibility fixture rendered four fittings with lines under Xvfb at 960 × 760 with eight llvmpipe workers. Each pose used eight blocks per version with four settling and twelve timed frames, reversing the order halfway through. Median frame times changed from 22.83 to 23.69 ms close up, 18.77 to 18.54 ms at the middle distance and 17.49 to 17.95 ms farther back. Draw counts matched in each pair. The construction saving did not translate into a consistent frame rate gain. Windows performance remains untested.
