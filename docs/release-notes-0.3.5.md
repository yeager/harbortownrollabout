# Harbortown Rollabout v0.3.5

## Changes

- Improved fire-appliance lower bodywork and several heavy-truck cabs, glazing, headlamps, panels and driver positions.
- Added small blue/white warning modules around emergency vehicles and improved amber work-vehicle beacons. Recovery trucks use amber lights instead of inherited blue optics.
- Added the recorded tram-crossing warning sound and improved localized heavy-recovery lettering, including Swedish accented characters.
- Reduced redundant pedestrian, traffic-turn and warehouse work. Fixed silo hardware shares instanced geometry while retaining its original detail.
- Improved side-window frames and retained current walking/driver-pose refinements.
- Expanded the localized 30-second performance logger with synchronized renderer samples, hardware information and graphics-memory measurements.

## Downloads

- **Windows x64:** run the installer, then open **Harbortown Rollabout** from the Start menu.
- **macOS Apple Silicon:** use the arm64 DMG (macOS 13 or later).
- **macOS Intel:** use the x86_64 DMG (macOS 11 or later).
- **Linux x86_64:** choose the DEB, RPM or portable tar.gz. Linux requires glibc 2.35 or later. Keep the executable and PCK together in the portable distribution.

The macOS applications are ad-hoc signed. Verify downloads against `SHA256SUMS`.

## Performance and scope

This release uses the project's checksum-pinned Godot NG editor and matching desktop templates. Experimental renderer caches, AABB reuse and animated world-matrix instancing remain disabled and are not part of this release. Fewer calculations or draw calls do not establish a general FPS improvement; native Windows RTX 4060 gameplay verification remains open.

Android and iPad signing/builds are not included in this desktop release.
