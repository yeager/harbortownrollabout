# Harbortown Rollabout 0.3.3

- Reduces fixed mesh submissions on the ambulance and fire engine while preserving doors, wheels, warning lights and other moving parts.
- Improves fire-engine contact with parked cars and street lamps. A collision stops or damages the appropriate object instead of letting the truck pass through it.
- Enables the existing 22 conservative building occluders by default on desktop Compatibility (OpenGL). The Graphics menu can turn this off. Existing saved choices are respected.
- Starts new Compatibility profiles with streetlamp cast shadows off on Linux as well as Windows. Streetlamps still illuminate roads and nearby objects; the Graphics menu can restore shadows. Existing saved choices are respected.
- Improves frame-capture metadata and adds controlled render measurements for the ongoing performance work.

## Downloads

- **Windows x64:** run the installer and open Harbortown Rollabout from the Start menu.
- **macOS:** choose the Apple Silicon (`arm64`) or Intel (`x86_64`) DMG and drag Harbortown Rollabout into Applications. Apple Silicon requires macOS 13 or later; Intel requires macOS 11 or later. The applications use ad-hoc signing.
- **Linux x86-64:** use DEB, RPM or the portable tar.gz. Keep the executable and PCK together in the portable installation.

Use `SHA256SUMS` to verify downloads. DEB and RPM copies are also mirrored and indexed in `yeager/debian-repo` and `yeager/rpm-repo` after publication.

## Known limitations

Frame rate remains below the 30 FPS target in some city scenes on the local Radeon test machine, and Windows RTX 4060 gameplay performance remains unverified. The local improvements are not a guarantee of playable performance on every computer. NVIDIA DLSS, HDR display, MetalFX and VRS still need direct supported-hardware validation.

Android and iPad signing remain deferred. This release contains desktop packages only.
