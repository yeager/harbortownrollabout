# Harbortown Rollabout 0.3.1

This update brings the current city, vehicle and interface changes to Windows, macOS and Linux, built with Godot 4.8 RC 2.

## Changes

- The city follows the device’s current local time by default, with saved manual day/night/cycle overrides.

- Updated Tvärbanan tram geometry and passenger cabin, with doors opening on the platform side at a stop.
- Added the snow-clearing vehicle and expanded vehicle-specific city activities.
- Refreshed the menus, settings and About window, and updated the language catalogs.
- Long driving-setting labels wrap in small windows, including with larger text.
- The map search field fits full translated addresses, including long Spanish street names on tablet layouts.
- Added seated crews to the loading-bay trucks, including fitted seats and steering controls. Driver occupancy is checked across the player road fleet, special activities and autonomous traffic.
- Removed the construction-site perimeter fence and its collision barriers, opening access across the former boundary.
- Restored save/resume support for forklift and work-basket jobs, including damaged street lamps and signs.
- Restored the procedural container carrier and repeatable pickup/delivery jobs alongside the newer hooklift truck, with separate working yards.
- Preserved published bucket-truck, emergency-doctor and container-truck saves when loading the expanded vehicle fleet. New checkpoints store vehicle identities as well as indices.
- Emergency lights and sirens start switched off, including when resuming a saved drive. Ordinary engine audio remains available.
- Vehicle collision clearance follows the actual front and rear overhangs, improving departure from tight bays.
- Separated the workshop's washing, unloading and repaired-car spaces, with aligned driveway crossings and a forward route out to Station Avenue.
- The road scooter follows a closed traffic circuit with directional lanes and traffic signals.
- Includes further vehicle-access, road-layout, audio and rendering fixes.

## Downloads

- **Windows x64:** install the `.exe` package, then launch **Harbortown Rollabout** from the Start menu.
- **macOS Apple Silicon:** use the `arm64.dmg` package.
- **macOS Intel:** use the `x86_64.dmg` package.
- **Linux x86-64:** choose DEB, RPM or the portable `.tar.gz`. Keep `harbortown` and `harbortown.pck` together in the portable installation.

Both macOS packages require macOS 11 or later and use ad-hoc signing.

Use `SHA256SUMS` to verify downloaded files. Linux packages are also mirrored and indexed in `yeager/debian-repo` and `yeager/rpm-repo` after publication.

## Traffic and service-yard corrections

- Recovery-truck collision checks use the actual front and rear overhangs at obstacles and canal banks.
- Separate workshop unloading, repaired-car parking and wash areas, with connected crossings and a northbound departure corridor.
- The helmeted road scooter follows a signal-controlled traffic circuit and keeps moving toward a safe refuge when it cannot fully pull aside for an emergency vehicle.

- Tram boarding treads follow the platform lip, and doors remain closed when the train is moving or displaced from its stop. The current 72-seat interior and weather shelters are preserved.
- Workshop sign supports stand on the grass clear of the service-yard paving.

- SandCat has a dedicated model-rendered gallery image, and the restored container truck advertises its own container jobs.
- The hooklift truck parks fully clear of the construction site’s open rear walking boundary.

## Known limitations

City rendering remains expensive on some machines, including reported Windows RTX 4060 configurations. This release does not claim to resolve that performance problem. The Performance graphics preset and adaptive graphics controls are available while optimization continues. Experimental parked-vehicle batching remains disabled by default; local held-scene gains are not a guarantee of gameplay FPS on another system.

Android and iPad signing remain deferred. This release contains desktop packages only.
