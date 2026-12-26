# Reuse the traffic list during turn checks

The traffic update already gathers visible road actors, including tram-route cars. Turning vehicles now reuse that list during clearance searches. The list preserves iteration order and holds live nodes, so later searches see transforms changed earlier in the tick. The standalone search still gathers a list when none is supplied.

On pinned Godot NG `26443087b`, 2,880 turn cases matched the original search, including bends, wraparound, yield offsets, parked vehicles, supports and the player. A separate check moved a blocker after list creation and confirmed the updated position was observed. Junction, emergency traffic, route-probe and network-contact scenarios passed.

A 1,024-search alternating test with 30 visible actors took 70.151 / 66.508 / 66.547 / 70.369 ms for fresh / shared / shared / fresh lists. This measures the isolated search, including list construction. An AMD OpenGL 240-frame Bakery drive retained focus, matched the established traffic checksums and produced a reviewed endpoint image. Whole-game FPS improvement and Windows performance remain unverified.
