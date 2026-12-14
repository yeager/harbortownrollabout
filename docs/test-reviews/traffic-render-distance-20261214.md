# Moving traffic outside the camera range

Godot NG still prepared moving traffic meshes beyond the camera's far plane. The game now hides only a traffic model after it is more than 10 m beyond a conservative range of `camera.far + max(20 m, model reach + 10 m)`. It restores the model when the camera comes back within that range. The actor, route and collision footprint continue updating while the model is hidden. Models hidden by another system are left alone.

In a same-process ABBA held-scene comparison on the local Radeon, three moving models were culled. Median render setup changed from 3.919/3.925 ms to 3.162/3.120 ms. Median frame time changed from 25.848/25.139 ms to 24.217/24.441 ms. Draws (15,248) and primitives (1,236,124) were identical in all blocks because the three models were already outside the view. These are local scene measurements, not an RTX 4060 or sustained driving result.

A graphical 960×600 original/culling pair was pixel identical. The distance transition test confirmed that models keep moving while hidden, return as the camera approaches, and stay visible with a longer camera range. Normal daytime driving covered 4.86 m in 120 focused frames; up to five distant traffic models were hidden, all beyond the camera margin. The resulting screenshot was reviewed in Godot. `traffic_turn_indicators`, `junction_queue` and `traffic_network_contacts` passed with fresh user data. The editor import also passed.

The broad performance target remains open: GPU time, night driving and RTX 4060/Windows still need measurement.
