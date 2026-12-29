# Autonomous hospital flight

The existing 124-second route lands 17 seconds after the simulation starts. Both skids rest on the hospital helipad for 15 seconds. The medical helicopter stays outside the vehicle selector and boarding system.

The previous flight stopped vertically above the roof at both the start of final descent and the end of vertical climb. The new path matches vertical velocity across these two transitions while retaining zero vertical speed on the pad. The continuity test failed on the previous path.

Pinned Godot NG 26443087b passed the hospital helicopter scenario over three circuits. The seat action at both doors left the player on foot, and takeoff left the walker behind. The hospital handoff scenario also passed, including doctor car boarding and exit.

[Linux Compatibility captures](../verification/hospital-flight-cycle.jpg) show the game at flight times 42, 53, 65 and 69 seconds. The four sampled heights above the landing surface were 5.33, 0, 6.22 and 18.21 metres. The snapshots use a fixed heading and a camera following the aircraft. Continuous motion was checked separately in the scenario.
