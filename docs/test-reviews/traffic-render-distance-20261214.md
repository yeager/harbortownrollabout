# Moving traffic outside the camera range

Godot NG still prepared moving traffic meshes beyond the camera's far plane. The game now hides only a traffic model after it is more than 10 m beyond a conservative range of `camera.far + max(20 m, model reach + 10 m)`. It restores the model when the camera comes back within that range. The actor, route and collision footprint continue updating while the model is hidden. Models hidden by another system are left alone.

In a same-process ABBA held-scene comparison on the local Radeon, three moving models were culled. Median render setup changed from 3.919/3.925 ms to 3.162/3.120 ms. Median frame time changed from 25.848/25.139 ms to 24.217/24.441 ms. Draws (15,248) and primitives (1,236,124) were identical in all blocks because the three models were already outside the view. These are local scene measurements, not an RTX 4060 or sustained driving result.

A graphical 960×600 original/culling pair was pixel identical. The distance transition test confirmed that models keep moving while hidden, return as the camera approaches, and stay visible with a longer camera range. Normal daytime driving covered 4.86 m in 120 focused frames; up to five distant traffic models were hidden, all beyond the camera margin. The resulting screenshot was reviewed in Godot. `traffic_turn_indicators`, `junction_queue` and `traffic_network_contacts` passed with fresh user data. The editor import also passed.

The broad performance target remains open: GPU time and RTX 4060/Windows still need measurement, and sustained night driving needs a paired performance comparison.

## Night driving follow-up

The same 120-frame route was repeated in the forced night setting with fresh user data. It travelled the same 4.86 m, hid at most five traffic models, and exited normally. Its local Radeon median was 54.006 ms and 95th percentile 68.143 ms. The captured frame shows the near ambulance, road and nearby lights present; no missing near traffic model was seen. This separate night run is a functional and visual check, not an A/B performance measurement, so it does not establish a night-time speedup. RTX 4060/Windows remains untested.

A same-process frozen night view alternated original/culling/culling/original over four 110-frame blocks, with 30 warmup frames per block. Three models were culled. Median render setup was 7.585/7.477 ms for original and 6.443/6.773 ms for culling, a reduction of roughly 0.7–1.1 ms. Median frame times were 31.537/31.576 ms for original and 31.637/31.867 ms for culling. Draw calls and primitives remained 16,330 and 1,442,698 in all blocks. This confirms less CPU setup work at night in the held scene, but no measurable total frame-time gain there. A sustained paired night drive remains open.
