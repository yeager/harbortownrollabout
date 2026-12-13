# Harbortown Rollabout 0.3.2

- Uses the checksum-pinned Godot-ng engine based on official Godot 4.8 stable with matched Linux, Windows and macOS export templates.
- Adds named FSR 1.0/FSR 2.2 graphics choices and hardware-filtered MetalFX spatial/temporal choices. MetalFX temporal resolution respects device limits, including adaptive resolution.
- Adds optional screen-space reflections, screen-space indirect lighting, HDR output/calibration/status, MSAA 8x and additional high-refresh frame caps. HDR display and Apple hardware validation remain pending.
- Adds optional Balanced/Performance variable rate shading on supported devices. The center retains full shading density and maps are cached. VRS starts off; actual VRS scene quality and performance still need supported-hardware testing.
- Adds experimental DLSS Super Resolution/DLAA selection for supported NVIDIA RTX hardware with the NGX-enabled Forward+ Vulkan engine. Unavailable runtimes retain the saved request and use ordinary rendering. Frame generation and ray reconstruction are not implemented. Actual RTX quality and performance validation remain pending.
- New Windows profiles use a 130 m view distance and adaptive graphics where supported. Existing profile choices stay saved. Adaptive recovery can roll back a quality increase that reintroduces sustained slow frames.
- Includes and verifies Windows Direct3D 12 dependencies even when the game starts in OpenGL, with the corresponding runtime notices. Linux exports retain the matching optional DLSS runtime/notices.
- Fixes the engine's large-city index-resource ceiling and the VRS palette conversion. Native/FSR1/FSR2 real-city views and settings/save/reset tests pass locally. These checks do not establish Windows/RTX performance or full HDR/Metal/VRS hardware acceptance.
- Disables the extra depth prepass after matching local day/night images. Local timing improvements remain provisional; no Windows/RTX performance guarantee is made.
- Fixes shared traffic clearance for independent avenue cars and standing street posts. Long vehicles follow the curved roadway and protect their turning footprint.
- Avoids repeating unchanged traffic transforms, preserving the scooter deck height. No cross-platform FPS gain is claimed from this change.
- Linux packages declare the verified glibc 2.35 minimum.
- Updates all six translation catalogs for the new settings.

## Downloads

- **Windows x64:** run the installer and open Harbortown Rollabout from the Start menu.
- **macOS:** choose the Apple Silicon (`arm64`) or Intel (`x86_64`) DMG and drag Harbortown Rollabout into Applications. Apple Silicon requires macOS 13 or later; Intel requires macOS 11 or later. The applications use ad-hoc signing.
- **Linux x86-64:** use DEB, RPM or the portable tar.gz. Keep the executable and PCK together in the portable installation.

Use `SHA256SUMS` to verify downloads. DEB and RPM copies are also mirrored and indexed in `yeager/debian-repo` and `yeager/rpm-repo` after publication.

## Known limitations

City rendering remains expensive on some machines, including reported Windows RTX 4060 configurations. This release does not claim to resolve that performance problem. The broader modern-graphics work remains active, with real RTX, HDR-display, MetalFX and VRS-hardware validation still open. Frame generation and ray reconstruction are not implemented.

Android and iPad signing remain deferred. This release contains desktop packages only.
