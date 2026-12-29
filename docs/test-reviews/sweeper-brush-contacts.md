# Sweeper brush contacts

The patrol checks 44 loose leaves each moving step. The previous nested loop read both global transforms and recomputed the ground contact offset for each visible leaf and brush pair. The new pass samples each brush once on encountering the first visible leaf. The buffer belongs to the sweeper and refreshes on each nonempty pass, even when the player and patrol alternate. Leaf order, strict 0.4 m 3D distance, audio position and separate mission pile handling are preserved.

Linux Godot NG 26443087b headless, single CPU affinity, baseline c6bf989c. Two brushes above the leaves to keep visibility constant, 16,000 calls per block, ABBA BAAB. Mean microseconds per loose leaf pass over four blocks per version.

| Visible of 44 | Original | Revised |
|---:|---:|---:|
| 44 | 6.884 | 4.387 |
| 22 | 4.096 | 2.888 |
| 0 | 1.227 | 1.220 |

An initial temporary array and shared mission loop took 2.06 µs on an empty street and was discarded. These are isolated CPU times. They do not measure scene FPS.

A synthetic two-brush trace compared sound events, job masks and completion at 160 positions on the ground and another 160 four metres above. All 56 leaves and piles triggered once on the ground and none above. The street sweeper scenario passed on the staged script, including removal and replacement of active brushes, 22 leaves per surface, yielding, traffic resumption, checkpoint and single reward for twelve piles.

[Before and after one sweep](../verification/sweeper-brush-edge.jpg) in Compatibility. The loose leaf 393 mm ahead of the brush center disappeared. Both farther leaves remained visible. Only a 73 × 39 pixel region changed in the 960 × 760 source capture. The bright white object at right is the mission marker.
