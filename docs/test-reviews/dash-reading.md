# Dashboard speed refresh

The 3D speed labels now share the last rounded speed. Replacing the vehicle or receiving a translation notification invalidates it. Direction, analog needles, fill bars and reverse camera still update independently.

Compared with f7197865 on pinned Linux Godot NG 26443087 using isolated XDG profiles in control, candidate, candidate, control order. Disable processing and 3D rendering, seed 74, start the main scene, load vehicle 54, refresh UI and set speedometer_actor to ambulance. Time ten blocks of 5,000 calls to _refresh_status with measured_speed set to float(i % 1200) / 60.0 before each call. Discard block one per process.

Median microseconds per call fell from 13.568 to 12.821 in the first pair and 13.225 to 12.752 in the reverse pair. This measures a CPU path with frequent repeated integer readings. It establishes no gameplay FPS or Windows result.

Six full RGB images matched exactly under Linux Compatibility llvmpipe at 960 × 760 for Axel and Alma at 0, 36 and 125 km/h. See [display crops](../verification/ev-speed.jpg). At a constant 125, switching to Norwegian and then Swedish yielded km/t and km/h for each driver. The focused gallery scenarios exercise the grand tourer's two displays and the pickup's reverse camera.
