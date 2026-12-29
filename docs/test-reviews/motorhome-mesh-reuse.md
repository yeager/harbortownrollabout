# Motorhome roof and window reuse

Road IDs 49 and 52 both load the same coach scene. Before attaching the trailer, the first build generates the opaque glazing and trim meshes. Later builds share these two arrays while keeping their own movable scene nodes and material overrides. Changing either coach source independently would require separate geometry.

Headless Linux Godot NG against a17bc217. After one warmup block per version, four blocks of 24 fresh instances per version ran in ABBA BAAB order. Mean trim setup fell from 1,421 to 56 microseconds. Including coach instantiation with the packed scene already loaded, the mean fell from 1,722 to 364 microseconds. This excludes instrument setup, trailer attachment and the rest of the vehicle switch. The first instance still pays the mesh construction cost. No steady-state FPS gain is implied.

Both surface arrays matched the old builder exactly. A separate Compatibility run freed the first coach before rendering a second one. The four paired [roof views](../verification/motorhome-crown.jpg) used identical draw counts and pixel-identical RGB output against a17bc217. The linked sheet records the original shape change. Its right column shows the geometry retained here.

The two gallery driving tests confirmed that both parked coaches and the active vehicle had distinct nodes referencing the same two meshes. The campsite test passed with a maximum articulation of 18.76 degrees.
