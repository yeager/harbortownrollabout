# Harbortown Rollabout

![Harbor Town Rollabout](branding/rollabout-en.png)

Choose Axel or Alma and explore a waterfront neighbourhood inspired by Hammarby Sjöstad in Stockholm. Drive a bus, collect the bins or leave your vehicle at the quay and take the ferry. You can follow a job or just see where the road goes.

Select **3D models** in the main menu to inspect 34 additional models. Drag to rotate, scroll to zoom and use the arrow keys to switch models. Viewing a model leaves your driving selection unchanged.

## What's new in v0.3.13

- Choose from 105 gallery entries. The nine new vehicles include a tuk-tuk, a classic pickup, a V12 grand tourer and a motocross bike. Try the monster truck course on a bike, an ATV or a buggy.
- Listen for the phone after a minute of driving in free roam. Press **T** to answer. In the family estate, golf cart or one of the ten everyday cars, you can deliver buns, return lost keys or bring flags to the square.
- Tune in to five new radio songs in German, Spanish, French, Norwegian Bokmål and Finnish.
- Lower the recovery truck bed without it passing through the rear tyres. Watch the ambulance helicopter make smoother approaches and departures at the hospital.
- Look for tactile paving at crossings, new brickwork along the townhouse row and better spacing around aircraft in the aviation museum.
- Pedestrians and traffic do less repeated work when checking crossings and parked vehicles.

See the [release notes](https://github.com/yeager/harbortownrollabout/releases/tag/v0.3.13) for downloads and verification details.

## More vehicles

The **Cars** category now includes ten everyday hatchbacks, estates, saloons, SUVs and a passenger van. They also appear in city traffic in different colours. Choose **Golf cart** under **Leisure vehicles** for a small electric vehicle with a gentler speed limit.

## Car wash

Choose **Car wash** on the map to find its separate drive-through building. Drive in and stop between the yellow lines to clean a dirty vehicle. A red signal and a message warn you when your vehicle is too large; reverse out and choose a smaller car.

## Container truck

Choose **Container truck** under **Work vehicles**. Open the in-game phone and choose **Take a container job**. Follow the arrows and stop in the marked bay. Select **Load container**, then drive to the delivery bay and select **Unload container**. The truck lines itself up within the bay and works the hooklift. The delivery earns 15 points and 15 coins, and you can accept a new job on the phone. If you quit during loading or unloading, **Continue** takes you back to the start of that operation with the container in its previous position.

## Download and play

Choose the download for your computer. During startup, the bar below the logo follows the game as it loads and builds the town. The line above it shows the current step and an estimate of the time remaining.

| Platform | Download | Launch |
| --- | --- | --- |
| Windows (x64) | [Windows installer](https://github.com/yeager/harbortownrollabout/releases/download/v0.3.13/harbortown-0.3.13-windows-x64.exe) | Run the installer, choose your language, then open **Harbortown Rollabout** from the Start menu. |
| Mac with Apple Silicon (M-series) | [Apple Silicon DMG](https://github.com/yeager/harbortownrollabout/releases/download/v0.3.12/harbortown-0.3.12-macOS-arm64.dmg) | Open the disk image and drag **Harbortown Rollabout** into **Applications**. |
| Mac with an Intel processor | [Intel Mac DMG](https://github.com/yeager/harbortownrollabout/releases/download/v0.3.12/harbortown-0.3.12-macOS-x86_64.dmg) | Open the disk image and drag **Harbortown Rollabout** into **Applications**. |
| Ubuntu or Debian (Intel or AMD, 64-bit) | [DEB package](https://github.com/yeager/harbortownrollabout/releases/download/v0.3.13/harbortown-0.3.13-x86_64.deb) | Install the package, then open **Harbortown Rollabout** from your apps. |
| Fedora (Intel or AMD, 64-bit) | [RPM package](https://github.com/yeager/harbortownrollabout/releases/download/v0.3.13/harbortown-0.3.13-x86_64.rpm) | Install the package, then open **Harbortown Rollabout** from your apps. |
| Linux x86-64 and Steam Deck | [Linux tar.gz](https://github.com/yeager/harbortownrollabout/releases/download/v0.3.13/harbortown-0.3.13-linux-x86_64.tar.gz) | Extract the archive, then run `./harbortown` from that folder. |

The Windows and Linux downloads are v0.3.13. The Mac downloads are v0.3.12, the most recent release with Mac builds. Check your download against `SHA256SUMS` on the release page.

Linux packages require glibc 2.35 or later.

On the Ryzen 9 9950X3D Linux workstation, run `tools/run_local_x3d.sh` from the source checkout. By default it starts pinned Godot NG on the processor's [larger L3 cache cluster](docs/test-reviews/x3d-cache-affinity-amd-20261219.md), using X11/OpenGL Compatibility and Separate rendering. Other rendering paths default to Safe unless a thread mode is requested. Godot marks Separate as experimental. Use `HARBORTOWN_RENDER_THREAD=safe tools/run_local_x3d.sh` or `tools/run_local_x3d.sh --render-thread safe` for the Safe fallback. The [current Bakery and startup comparison](docs/test-reviews/gl-only-x3d-thread-amd-20261222.md) covers this local launcher; installed-game defaults remain Safe.

To use a local development build with this launcher, put the full 40-character Godot NG commit hash in `$XDG_CONFIG_HOME/harbortown/godot-ng-revision` (default `~/.config/harbortown/godot-ng-revision`) and put the matching `godot-ng` on PATH. The launcher checks the nine-character revision reported by the binary. The environment variable `HARBORTOWN_ENGINE_REVISION` overrides the file. Use `HARBORTOWN_ENGINE_REVISION="" tools/run_local_x3d.sh` to run the pinned `godot-4.8` instead. Export templates and the release lock stay unchanged.

Axel and Alma have [fitted faces, walking outfits and menu portraits](docs/model-reviews/bundled-cast.md). Personal overrides in `user://portraits` still work. Three neighbours walk the quay and a deckhand rides Lotten. Starting with Alma saved swaps the blue jacket for teal. The neighbours stay the same until the next launch.

Normal game launches and exports use the [fitted Tripo vehicles](docs/model-reviews/local-bodies.md). The original rigs still supply driving controls and serve as fallbacks. For a stock comparison from source, run `HARBORTOWN_VEHICLE_BODIES="" tools/run_local_x3d.sh`.

The Apple Silicon package requires macOS 13 or later; the Intel package requires macOS 11 or later. Both use ad-hoc signing.

On a Mac, open **Apple menu → About This Mac** if you’re unsure which download to choose. If you see an M-series chip, choose Apple Silicon. These are preview builds. The Windows installer and both Mac downloads pass an automated start check on their respective systems.

On Fedora, the RPM pulls in DejaVu Sans for the shop signs. If you use the portable archive on a minimal Fedora installation, install the `dejavu-sans-fonts` package first.

The city follows your device’s current local time by default. In **Settings → World**, choose **Time · Day**, **Time · Night** or **Time · Day and night** to override it, or **Time · Current time** to follow the clock again. Your choice is saved.

## Graphics performance

For an experimental Linux performance comparison, launch the installed game with:

```sh
harbortown --render-thread separate
```

For the portable archive, run `./harbortown --render-thread separate`. Godot reports that separate rendering is experimental. Local Radeon tests on the bakery and warehouse routes showed lower median frame times, with consistent final-view geometry. An older engine's graphical warehouse scenario logged an AMDGPU context-loss diagnostic at shutdown. The current pinned-engine [GL-only recheck](docs/test-reviews/gl-only-x3d-thread-amd-20261222.md) covers startup, warehouse, vehicle-switching and Lotten views; coverage is limited to the tested AMD Linux scenes. If you see rendering problems or instability, close the game and start it normally. The command applies only to that launch and does not change saved graphics settings. Use `--render-thread safe` for an explicit main-thread comparison. See the [local measurement report](docs/test-reviews/bakery-render-cost-20261219.md) for results and limitations.


New Windows graphics profiles start with MSAA and streetlamp shadows off and distant parked vehicles hidden. They start with a 130 m view distance and adaptive graphics enabled where supported. New profiles using the Compatibility renderer on other systems also start with **Streetlamp shadows** off; the streetlamps still light the road. On desktop systems using Compatibility, **Hide objects behind buildings** is on by default. Change either setting in the Graphics tab if needed. Distant buildings appear later as you approach. For a longer fixed view, select 220 m and turn off adaptive graphics. The game keeps choices already saved in a profile.

**Settings → Graphics → Use performance settings** sets the starting 3D resolution to 75%, enables adaptive graphics where supported, turns off MSAA where available, sets the view distance to 130 metres, disables extended view distance and streetlamp shadows, and hides parked vehicles beyond 80 metres. Parked vehicles reappear as you approach. The preset also lowers the resolution of sky reflections and sets **Model detail** to **Low**, so models with detail levels switch to simpler geometry sooner. Select **High** or **Graphics default** to restore more detail. If sun shadows are enabled, the preset limits their range to 24 metres. In Forward+ and Compatibility, the preset also limits distant parked vehicle shadows and enables **Hide objects behind buildings**. The separate shadow switch keeps nearby parked vehicles casting shadows even when distant vehicles are visible. You can adjust those options individually afterwards. Extended view distance shows distant parked vehicles again. On Windows, the default sun shadow range is 24 metres. Choose **On** under **Sun shadows** for the full range.

**Settings → Graphics** offers optional atmospheric haze and planar water reflections. Forward+ also offers volumetric sunlight with sun shadows and portrait focus. For a portrait, stand still on foot and orbit to the front with a middle-mouse drag, right stick or touch swipe. The camera moves closer and keeps the eyes sharp. Moving away restores the wider view. The performance preset disables all four effects.

For local performance testing in Godot, pass `-- --experimental-parked-batching` after the project launch arguments to try batching seven parked vehicles. The experiment covers the recovery truck, rally coupe, city bus, ladder truck, racing sports car, fire engine and pickup truck. It stays off by default. Nearby vehicles keep their original geometry; combined background geometry reuses the models’ existing detail levels.

The source checkout also offers `-- --experimental-tram-seats` to try native instancing of fixed seat geometry in both full-length trams. It stays off by default while wider visual and performance checks continue.

A separate experiment in the source checkout uses `-- --experimental-pump-instancing`. It shares repeated native meshes within their original parent. It stays off by default because local frame-time results were mixed.

**Settings → Graphics → Traffic headlight range** controls how soon traffic headlights fade with distance from the camera. **Short range** fades the beams from 18 to 28 m. **Graphics default** fades them from 32 to 46 m. The car's visible lights, emergency flashes and the player's headlights keep their own settings. The performance preset selects the short range in Compatibility.

**Settings → Graphics → Hide objects behind buildings** skips drawing objects hidden by solid buildings. It defaults to On in desktop Compatibility and in Forward+ on Linux desktops. The Performance preset enables it in both renderers. You can turn it off independently.

**Settings → Graphics → Adaptive graphics** lowers the 3D resolution in steps when the frame rate stays low. If the resolution reaches 50% and the slowdown persists, it shortens the sun shadows. Compatibility can reduce their range to 12 metres. Forward+ and Mobile can temporarily turn them off. During a severe slowdown, the game reduces sun shadows first and shortens the view distance in steps down to 100 m. It then lowers model detail before reducing the 3D resolution if **Model detail** is set to **Graphics default**. When automatic model detail is active, a sustained recovery restores resolution first, then model detail, view distance and shadows. If performance drops again soon after a quality increase, the game reverses that increase and waits longer before retrying. The selected **View distance**, **3D resolution** and **Sun shadows** settings stay saved. Select **100 m** under **View distance** to draw less of the distant city. **Show more of the city in the distance** keeps the extended camera range. The setting aims for up to 60 FPS and respects lower frame-rate caps and display refresh rates when V-Sync is on. Menus and HUD stay at their normal resolution. New Windows profiles enable adaptive graphics where supported. On other platforms, turn it on manually or choose **Use performance settings**. The option is hidden when DLSS is active.

An NGX-enabled godot-ng build can offer **NVIDIA DLSS** on NVIDIA desktop hardware. Select it under **Settings → Graphics**, then restart: the game selects Forward+ with Vulkan and checks actual GPU/driver support before enabling Super Resolution. Unsupported or missing runtimes keep ordinary rendering, and the saved request remains available for a later restart. Exported Linux and Windows builds need the matching DLSS runtime and its NVIDIA license beside the executable; `tools/stage_dlss_runtime.py` copies them from matched export templates. Use **DLSS quality** to control input resolution. DLAA uses native resolution. DLSS frame generation and ray reconstruction are not implemented. RTX quality and performance still require real hardware verification.

**Variable rate shading (VRS)** appears only when the active Forward+ or Mobile device reports support. It is off by default. **Balanced** and **Performance** reduce shading detail near the edges while retaining full shading in the center; the menus keep their normal resolution. The maps are cached rather than regenerated every frame. Actual VRS hardware quality and performance validation remain pending.

The graphics-mode choices include **AMD FSR 1.0** and **AMD FSR 2.2** in Forward+. **Apple MetalFX** spatial/temporal choices appear when the active Metal device reports support. From OpenGL on a supported Mac, select Forward+, restart, then choose MetalFX. **Intel XeSS** and **AMD FSR Upscaling** appear when the engine build includes them, which current downloads do not. If the graphics card lacks support, the game continues with ordinary scaling. Both are experimental and unverified on hardware. Changes apply after restarting. Hardware limits can constrain MetalFX temporal resolution; the resolution caption shows the effective limit and adaptive graphics respects it. Mac hardware validation is still pending.

Forward+ offers optional **Screen-space reflections (SSR)** and **Screen-space indirect lighting (SSIL)**. Both start off and may increase GPU cost. MSAA choices include **8×**, and frame limits include 144, 165, 240, 360 and 480 FPS; a higher limit does not guarantee that frame rate. On supported output backends, **HDR output** can request HDR while retaining SDR fallback. **HDR output status** shows the currently active output; it can change when moving between displays. Leave **HDR reference white** and **HDR peak brightness** at **Graphics default** to use operating-system values, or adjust the luminance in nits for your display. Actual HDR calibration and hardware validation remain pending.

To measure stuttering in current development builds, open **Settings → Graphics** and choose **Record 30-second performance log**, then play normally. The file name appears below the button; hover over it to see its full path. You can also start the game executable with `-- --capture-performance`. On Windows, run `.\harbortown.exe -- --capture-performance` from the installation folder in PowerShell. The capture measures the first 30 seconds of unpaused gameplay. If you quit normally sooner, it saves the frames collected so far. The game writes `performance-capture.csv` in its user data folder with the renderer, GPU, starting graphics settings, frame times, rendering times, draw calls, resolution, 3D scale, the camera range and the effective sun shadow range for each frame. A shadow range of 0 m means sun shadows were off. Current development builds also log rendered primitives, the effective mesh LOD threshold in pixels and whether occlusion culling was active. The capture also records the display refresh rate at startup and the V-Sync mode, frame-rate cap and window focus for each sample. A focus value of 0 means the window was out of focus for at least part of the interval. In current development builds the pipeline columns count render pipelines compiled since startup, including 2D UI and mesh loading. Compare adjacent rows to see whether a slow frame coincides with new compilations. In current development builds, `game_update_ms` measures wall time inside the main scene’s frame update. `frame_setup_cpu_ms` records engine-wide rendering setup time, and `physics_process_ms` records the last reported physics frame. Engine monitors may be delayed or unavailable in some builds; a zero value alone does not rule out a cost. These measurements are not separate pieces to add to interval wall time. Compare it with the rendering timers to see where slow frames spend time. The first recorded interval can include rendering work on entry. It is logged separately from the 30-second capture budget. The CSV header reports the first interval separately and calculates median, p95 and p99 using only subsequent intervals with continuous window focus. The development capture also records the player’s map coordinates, night blend, rain and snow intensity, whether the player’s warning lights were switched on, and whether the short traffic headlight range was active. It also records the camera’s world position, the 3D scaling mode, and the sky reflection resolution for each interval. The column `render_server_span_ms` measures elapsed time between Godot’s pre-draw and post-draw signals, including any waits. It overlaps other timings and can include multiple draws. Save each capture under a different name before repeating the same route with another setting.

In the current game, choose **Settings → Graphics → Record 30-second performance log**. The settings page shows the exact local file path on your system. A CSV appears immediately with a waiting note; start driving to collect frames. After recording or a normal quit, the page reports the saved frame count. If no gameplay was recorded, the waiting file remains so you can find the folder. The older portable diagnostics ZIP below uses a separate profile and path.

In the portable Windows diagnostics ZIP, extract the files and open `Start performance capture.cmd`. Start driving, then complete the 30-second capture or quit through the game menu to save a shorter run. Paste `%APPDATA%\godot\app_userdata\HarborTown-Diagnostics-20261211` into File Explorer to find `performance-capture.csv`. If the game closes before you can drive or the CSV is missing after a normal exit, check `logs\godot.log` in the same folder for startup and capture errors.

Before measuring a source checkout, run `python3 tools/check_import_cache.py` with Python 3.11 or newer. It checks generated files and Godot's recorded source checksums for tracked game imports. If the cache is missing or stale, run `godot-4.8 --headless --path . --import` with the pinned editor and check again. After changing import settings or the engine, use a fresh import even when the source bytes match. Raw assets loaded directly from the game pack have separate catalog and character checks.

From a source checkout, run `python3 tools/summarize_frame_capture.py first.csv second.csv` to compare exports or development benchmark CSVs. The summary skips unfocused intervals and the first gameplay interval. For each of the slowest intervals it prints the available location, darkness, graphics settings, game update time and changes in the pipeline counters. Use `--limit 10` to list more intervals.

Add `--log-adaptive-graphics` after the same `--` separator to write a console line whenever adaptive graphics changes the 3D resolution, view distance or sun shadow step. Each line includes measured and target FPS. The capture CSV also records the cumulative number of automatic graphics changes, so you can match them to the affected frames. A view range of 0 means the adaptive controller leaves the distance alone, such as when extended view distance is active.

For a slow launch, add `--log-city-startup` after the separator. It logs elapsed time between the city's loading milestones and the total from the start of city setup to the main menu. The `City startup frame wait` lines show how much of the following interval was spent updating the loading screen and waiting for the next process frame. It also logs model creation and depot setup times for each parked vehicle. With experimental parked-vehicle batching enabled, the log also reports cache hits and misses and the time spent checking, reading and preparing each cached mesh. Engine launch and the initial resource load happen before that timer starts.

To compare building occlusion, record the same drive with **Hide objects behind buildings** set to **Off** and again with it set to **On**. Keep the renderer, time of day and other graphics settings fixed. Omit the development flag `--building-occluders` because it forces occlusion on for both runs.

If roads or buildings briefly turn light blue, compare the same location in **Compatibility (OpenGL)**. Select it under **Settings → Graphics**, then restart the game. If the color still changes, record the street or landmark, weather, the selected graphics mode and the game version. A screenshot taken during the change helps identify which surfaces are affected.

If driving stutters, compare the same street in **Settings → Graphics** with **Show more of the city in the distance** off. For a night drive, try turning off **Streetlamp shadows**. To isolate the cost of directional shadows, compare **Sun shadows → Off** with **Short range** after applying the performance preset. To check whether pixel rendering is the bottleneck, compare **3D resolution** at **100%** and **75%**. The menus and text stay at their normal resolution. Compare one change at a time and use the same weather, camera and route.

The depth prepass is disabled by default to avoid drawing the city’s geometry twice. Tested local Linux/AMD views match with it on or off; Windows/RTX performance remains unverified. To compare it on your hardware, add `driver/depth_prepass/enable=true` under `[rendering]` in `override.cfg` beside the game files, preserving any existing settings, then restart.

### Steam Deck

Choose **Linux tar.gz** from the table above. In Desktop Mode, extract it into your home folder and keep `harbortown` and `harbortown.pck` together. To launch from Gaming Mode, use **Add a Non-Steam Game** in the desktop Steam client and select the `harbortown` executable. The game runs natively on SteamOS. While playing, press the **☰** menu button to pause, then press **left** on the D-pad to move from **Resume** to **Settings**, then press **A**. Use **L1/R1** to switch tabs. The driving hints use **R2** for gas and **L2** for braking on Steam Deck.

The game defaults to **Compatibility (OpenGL)**. In Swedish, the option is **Inställningar → Grafik → Kompatibilitet (OpenGL)**.

Under **Settings → Graphics**, change the 3D resolution, view distance, MSAA, texture filtering, frame rate limit, V-Sync, sun shadows and light glow while the game is running. Lowering the 3D resolution keeps the menus and text at their normal resolution. Forward+ and Mobile also offer post-process antialiasing. Forward+ adds contact shadows and offers TAA when temporal upscaling is off. **Reset graphics details** restores the rendering mode’s defaults. Changing the rendering mode still requires a restart.

If preview **v0.3.1-ci.10** closes before the menu appears on Steam Deck, create an `override.cfg` file in the folder with `harbortown` and `harbortown.pck`. Add these settings and start the game again.

```ini
[rendering]
anti_aliasing/quality/msaa_3d=0
```

If the file already exists, put the setting in its existing `[rendering]` section and preserve the other settings.

In the electric pickup, press **C** to switch to the driver's view. The center screen shows your speed and switches to the rear camera while you reverse.

## Gamepad

Connect a gamepad recognized by your system. Use the **D-pad** and the **bottom face button** (A on Xbox, Cross on PlayStation) to navigate and confirm in menus. Use the **left stick** to walk or steer and the **right stick** to adjust the camera. In a vehicle, the **right trigger** accelerates and the **left trigger** brakes. Release the left trigger after stopping, then press it again to reverse a road vehicle.

The **left face button** (X / Square) enters or exits a vehicle, the **top face button** (Y / Triangle) switches camera view, and the **right shoulder button** sounds the horn. On foot, press the **right face button** (B / Circle) to jump or the **bottom face button** for the current mission action. While driving, **B / Circle** toggles the siren or engine sound, and the **left shoulder button** toggles emergency lights on equipped vehicles. **Start / Options** pauses or resumes. **Back / Share** opens or closes the phone. If you get stuck, open the phone and select **Return to a safe place**. Click the **left stick** to unfold or put away the scooter, and click the **right stick** to open the town map in free drive. Close it with B / Circle or by clicking the right stick again. Holding the **left shoulder button** while walking forward makes the character run. On the scooter, push the left stick forward to accelerate or pull it back to brake. The amount of tilt controls the response. Axel and Alma put on a helmet automatically when they unfold the scooter. Fold it before walking on the sidewalk.

Open **Settings → Gamepad** to adjust the dead zones for the left stick, right stick and triggers independently, camera speed and horizontal or vertical camera inversion. Use **Reset gamepad settings** to restore the defaults. In Settings, use the **shoulder buttons** to switch tabs and the **D-pad** to change sliders.

If the controller you are using disconnects during play, the game pauses and closes the in-game phone if it is open. Reconnect it or press **P** on the keyboard to resume. If you hold the right stick while resuming or closing the phone, centre it to regain camera control.

In the excavator, hold the **left shoulder button** to control the arm. Move the **right stick** sideways to turn the cab and vertically to raise or lower the boom. Move the **left stick** vertically to move the outer arm and sideways to tilt the bucket. Release the shoulder button to return to track and camera controls. Release and press the trigger again if you held it while operating the arm.

On the motorboat, squeeze the triggers lightly to manoeuvre at low speed. On the tram, use the right trigger for gradual acceleration and the left trigger for gradual braking.

## Steering wheels and pedals

Open **Settings → Gamepad**, then scroll to **Steering wheel and pedals**. Assign each device and axis, capture the steering centre and both ends, and capture each pedal released and fully pressed. Adjust each dead zone as needed. Separate and inverted pedals are supported. Select **Combined pedals** only when accelerator and brake share one axis; that mode cannot represent both pedals pressed together.

Enable the setup, centre the wheel and release both pedals before driving. Repeat this after pausing, returning focus or reconnecting. Brake to a stop, release, then press again to reverse. Keyboard and a separate gamepad remain available. Calibrated wheel devices stay excluded from ordinary gamepad actions even when wheel driving is switched off; **Forget wheel and pedal setup** restores their ordinary gamepad handling.

This setup controls road vehicles. Use the existing keyboard, gamepad or touch controls for boats, trams and work-site machines. Calibration is saved per device identity; identical devices that cannot be distinguished must be disconnected or configured separately. Available axes depend on the operating system and device driver. Force feedback is not implemented.

## Tablet controls

Tap **Pause**, then **Settings** to open the game's options. Close Settings and tap **Resume** to continue. On Android tablets, the system **Back** control closes an open map, settings dialog or in-game phone. It closes an open receipt or the receipt list before closing the phone. During play, it can also pause or resume the game. If you switch away from the app during a trip, the game saves your progress and stays paused when you return.

Use the on-screen arrows to walk or steer. Hold the narrow green accelerator pedal or the wide copper-coloured brake pedal at the bottom right. To reverse a road vehicle, brake to a stop, lift your finger, then press the brake pedal again. Swipe in the middle of the game view to look around. The **✓** button appears when you can interact with a mission target.

In the excavator, tap **Arm controls**. Swipe sideways to rotate the cab or vertically to raise and lower the boom. Use the arrows to tilt the bucket and the **+** and **−** buttons to move the outer arm. Tap **Drive controls** to return to driving. If you are holding a pedal when you switch, lift your finger and press it again to move.

In the farm tractor in winter, tap **Spreader on** to stop spreading grit and salt while you plough. Tap **Spreader off** to turn spreading back on.

At an ice cream stop, tap **✓**, then tap the pictures that match the customer’s order. If the order has two flavours, tap them in either order.

## Your first drive

The main menu opens on **Emergency vehicles**. Switch tabs to browse other vehicles and scroll within a tab to see more. Select the star on a vehicle to add it to the **★** tab.

Click a vehicle picture, choose Axel or Alma, then select **Start driving**. Hold **W** to move, steer with **A** and **D**, and press **S** to brake. The arrow keys work too. If you prefer the mouse, hold the left button to drive and move the mouse sideways to steer. Hold the right button to brake. To reverse, stop, release the right button, then hold it again. **R** brings you back to a safe spot if you get stuck. Traffic moves aside when it has room to avoid a collision. With collisions enabled, hitting a traffic light knocks it down and slows your vehicle. Hold **V** and move the mouse to look around. To use **F12** instead, turn on **Use F12 to look around** under **Settings → Driving**.

Choose **Practice driving** on the main menu to start in a marked driving-school car on a traffic-free course. Practise staying within 20 km/h, stopping at the STOP sign and waiting for green. If you get stuck there, **R** returns you to a safe spot on the course. Select **Return to town** when you’re ready to explore.

![The marked driving-school car on the practice course](examples/driving-school-car.jpg)

On snowy roads, a sharp turn above about 22 km/h can make a vehicle slide sideways and leave tyre marks. Ease off and straighten the wheel to regain grip. Ploughed lanes also give the tyres more grip. Drive the farm tractor forward in winter snow to plough and spread grit and salt. Other vehicles get extra grip on the treated strip. Use the **Spreader on/off** button to keep ploughing without spreading. To toggle the spreader with **7** on the main keyboard or number pad, enable the numbered vehicle shortcuts under **Settings → Driving**.

At a traffic light, stop on red, slow down on orange and go on green. By default, you can drive through a red light, but the game warns you when you cross the line. If a police car is nearby, it stops you at the line for up to three seconds or until the light turns green. Turn off **Allow driving through red lights** in Driving settings if you want the game to stop your vehicle at the line. Collisions are enabled by default; both choices can be changed in Driving settings. If you stay stopped after the light turns green, cars queued directly behind you may honk until you move.

Turn indicators come on automatically as you steer. Look for blue **P** signs on Station Avenue, Norra kajgatan and Södra kajgatan, then park parallel to the kerb with the whole vehicle inside a white box.

The A-tractor tops out at 30 km/h. Cars may honk if they get stuck behind it.

Emergency lights and sirens start switched off, including when continuing a saved drive. Switch them on when you want to respond.

Wait before a junction if there’s a queue on the other side. When you drive an ambulance, police car or fire engine with its blue lights or siren on, traffic gives way where there’s room. You can proceed on red once the crossing is clear.

![Choosing a vehicle on the main menu](docs/screenshots/vehicle-selection.png)

**Gentle driving** keeps most vehicles at or below 30 km/h. The track coupe and gullwing coupe also use the 30 km/h limit during parcel jobs. With it on, you can complete a pickup or delivery by stopping at the marker. Open the phone with **T** to read where to go next.

## Things to try

- **Harvest barley at Kornvik.** Follow the farm lane southwest of the monster truck track. Approach the combine harvester at its cab ladder. The door opens as you approach; use the enter-vehicle button or F to take the seat. Use the camera button or C for the cab view. Look to the right to see speed and grain load on the cab monitor. Drive the cutter through 12 sections of barley, then cross the grain grate beside the brewery loading bay to earn 15 coins. Leave the cab with the same control.

- **Stop at Dax.** Select Dax on the town map and follow the drive-through arrows. Stop at the speaker to order, then drive around to the pickup window. Use the on-screen order and pickup buttons or press the bottom face button on your controller. A burger costs eight coins, paid at pickup.

- **Bring a patient to the hospital.** Take an ambulance assignment and collect the patient at the square. Follow the arrows to the covered ambulance bay on East Avenue, drive inside and stop. The drop-off receipt appears on your phone. Look up to see the air ambulance land on the roof.
- **Drive the ladder truck.** Choose **Ladder truck** under **Emergency vehicles** to start in bay 01 at the fire station. You can also walk to the parked truck and enter it from beside the cab. The rear camera appears on the right while you reverse and hides when you stop. Use the blue-light control to switch the roof lamps on or off. In the game, traffic gives way to the ladder truck when its blue lights are on and there is room to move over.
- **Drive bus 74 to Sickla udde.** Pick up your first passengers at the square and drop them off at the school. The display inside the bus shows the next stop.
- **Take the garbage truck on its rounds.** Empty the bins at the square and the clinic, then unload at the marina. A full truck takes longer to get moving. Each villa has bins for paper, plastic and glass. Stop with the back of the truck near the bin you want to empty and use the help control.
- **Get a job while exploring.** The phone rings after a minute of driving in free roam if a job is available and you have no active job or map destination. Stopped and paused time does not count. Collecting a star restarts the timer. Open the phone with **T** or the phone button. Select **Take a job** for the usual vehicle mission.
- **Help around town.** In the Family estate, Golf cart or one of the ten everyday cars, the bakery, school and marina take turns calling. Choose **I'll help!** to deliver buns to school, return lost keys to the marina or bring festival flags to the square. Follow the arrows and stop at each end until the progress bar fills. Each delivery earns 10 points and 10 coins. Choose **Not this time** to skip an offer, or **Other job** for the regular mission when available. To abandon a delivery, cancel its route on the map.
- **Haul gravel in the tipper truck.** Choose **Equipment yard** on the town map to find the excavator. Use it to dig from the pile and empty a bucket onto the loading deck. Switch to the tipper truck under **Work vehicles** and choose **Take a job** on the phone. Stop at each marked point and use the help control to collect the gravel and tip it for 15 coins.
- **Dig gravel as a job.** Choose the tracked excavator under **Work vehicles** and select **Take a job** on the phone. Scoop gravel from the pile and empty the bucket onto the loading deck for 10 coins. The tipper can collect the same gravel in a separate job.
- **Visit the construction site.** Choose **Construction site** on the town map in the western district. Watch the concrete mixer reverse up to the first house and pour into the formwork.
- **Race a monster truck.** Choose **Monster Truck** from the vehicle menu to start at the dirt track west of town. You can also find **Monster truck track** on the map and board the parked truck. Stop by the starting gantry and press **Space**, controller **A** or tablet **✓**. After the countdown, drive through all twelve markers in order. Finish ahead of the blue truck to win 35 coins.
- **Use the mobile crane.** Go to the mobile crane sign at the construction site on foot and press **Space** (controller **A**, tablet **✓**). Use **Left/Right** to swing and **Up/Down** to raise or lower the hook. Lower the hook over the beam and press **Space** to attach it. Raise the beam, swing it to the other marked pad, lower it, then press **Space** again to release it and earn 15 coins. Press **C** (controller **Y**, tablet camera button) to switch between the overview and the operator’s view, which follows the hook. Press **F** (controller **X**) to leave.
- **Lay a new road.** Choose **Asphalt paver** in the vehicle menu. Drive straight down the gravel lane to lay 25 metres of asphalt, then drive past the cones to clear the way. The large roller compacts the middle and the small tandem roller finishes the edges. The finished road earns 20 coins. Press C to switch between the driver view and the exterior camera.
- **Ride the cruiser motorcycle.** Choose **Leisure vehicles** or find the red cruiser next to the moped in the western equipment yard. Press **C** for the helmet view.
- **Ride the police motorcycle.** Choose **Police motorcycle** under **Emergency vehicles**, or walk up to it in the police station yard and press **F**. Follow the driveway out of the yard. Use the blue-light and siren buttons as you would in the police car. To patrol, choose **Take a job** on the phone and follow the markers to the square, the marina and the clinic. Stop at each marker and confirm the inspection.
- **Take a medical response call.** Board the doctor car at the hospital and choose **Take a job** on the phone. Stop at the square and press **Space** to call in the ambulance. Once it arrives, press **Space** again to confirm the handover. Then stop at the clinic and marina markers and press **Space** at each. On a tablet, tap **✓** for the same actions.
- **Drive the road milling machine.** Choose **Road milling machine** under **Work vehicles** in the vehicle menu. Free driving starts at the southern work vehicle yard. Drive straight ahead from the parking bay between the yellow lines to mill the eight-metre test lane. Completing the cut earns 15 coins and adds a receipt to the phone. After the truck pulls clear, park the mill off the lane and drive the asphalt paver along the same strip from west to east. Move the paver off the strip to let the roller compact the asphalt.
- **Drive the road marking truck.** Choose **Road marking truck** under **Work vehicles**. The truck starts at the southern work vehicle yard. Once the roller has backed away from the test strip, follow the dashed turquoise guide east to keep the spray nozzle just inside the asphalt edge. Press C to switch between the driver view and the exterior camera. On the paved area east of the yard, drive from west to east along the turquoise guide to paint five crossing stripes in a single pass and earn 15 coins. The parallel guide closer to the city wall marks the centerline pass. Follow it east to paint four separated dashes and earn another 15 coins. At the east end of the asphalt area, follow each of the four short turquoise guides from east to west. The four dividers mark three parking bays and earn another 15 coins. The driving view shows how much of the current stage is painted, and the next task appears in the driving view and phone as soon as the stage is complete.
- **Drive the vacuum truck.** Choose **Vacuum truck** under **Work vehicles** to start at the southern work vehicle yard. Press C to switch to the driver view. Drive straight ahead from its bay and stop at the yellow line with the rear hose over the flooded drain. Press Space or choose Empty the drain in the phone to lower the hose and drain the water. The status line shows when the hose is in place and the progress bar shows how much of the cycle remains. A full clearance earns 15 coins. Heavy rain can flood the drain again and start another job. Sustained heavy rain also floods a second drain, in the service bay beside the tram junction west of the work yard. Follow the new marker, face east and back up until the hose is above the grate.
- **Drive the concrete pump truck.** Choose **Concrete pump truck** under **Work vehicles** to start at the southern work vehicle yard with the boom folded and the stabilizers retracted. Press C to switch between the driver view and the exterior camera. To practise with the boom, stop in its own bay facing the same way as at the start. Press Space to deploy the stabilizers and unfold the boom. Once it is open, Q/E swing the boom and I/K, Y/G, O/L and the up/down arrows adjust the four joints. Press Space again to fold the boom and retract the stabilizers before driving. For the pour, reverse through the western entrance of the construction site and stop on the marked pump bay facing the avenue. In Gentle driving, press Space once at the construction site. The boom aims at the form and the mixer feeds the pump automatically. In manual mode, aim the hose over the square form with the boom controls. Completing the pour earns 20 coins.
- **Deliver a container with the hooklift truck.** Choose it under **Work vehicles** to start in the container yard. Follow the arrows and reverse straight to the first marker. Stop with the container directly behind your truck and press **Space** to load it. Drive straight ahead to the next marker, stop, and press **Space** to unload. Delivery earns 20 coins and a receipt in the phone. After delivery, choose **Take a job** in the phone to reset the container to the pickup bay for another run. Press **C** to switch between the driver view and the exterior camera.
- **Move gravel with the wheel loader.** Choose **wheel loader** under **Work vehicles**. Follow the marker to the stockpile and stop facing west with the bucket lowered. Open the phone and select **Scoop gravel at the stockpile**. The bucket rises for transport. Back out of the pickup spot into the open yard, then follow the next marker to the loading deck and stop facing west with the bucket raised. Select **Unload gravel onto the loading deck** to earn 10 coins and a receipt. The tipper can collect the gravel from the same deck. Use **Raise the bucket** or **Lower the bucket** on the phone when stopped to move the empty bucket or adjust it before a pickup or drop-off.
- **Drive the bucket truck.** Choose **Bucket truck** under **Work vehicles**. Press **C** to switch between the driver view and the exterior camera. In the driver view, hold **V** and look toward a main mirror to see behind the truck. Use the activity in the phone to get a job, then follow the marker. Stop near it before raising the basket. Use the activity again to finish the job and lower the basket before driving.
- **Drive the timber truck.** Choose **Timber truck** under **Work vehicles** to start with a load of logs at the southern work vehicle yard. Press C to switch between the driver view and the exterior camera. To practise with the crane, stop in the truck’s own bay facing the same way as at the start. Press Space to deploy the stabilizers, then use Q/E to swing, I/K for the main boom, Y/G for the knuckle and O/L to open or close the grapple. Press Space again to fold the crane before driving. In Gentle driving, deploying the crane at its bay also loads the spare log. Moving a crane control gives you manual control. To load by hand, grip the log from the left cradle and release it in the gap in the top row. Fold the crane and follow the sawmill marker west along the southern avenue. Stop in the striped receiving bay and press Space to hand over the load for 20 coins.
- **Drive the street sweeper.** Choose **Street sweeper** under **Work vehicles** to start at the southern work vehicle yard. Press C for the driver view. Drive forward over fallen leaves so the two front brushes can collect them. Follow the row of leaves straight ahead from the parking bay. The marker moves to the next uncleared pile, and the status line counts the piles you have already swept. Clearing all twelve patches earns 15 coins.
- **Drive the snow blower.** Choose **Snow blower** under **Work vehicles** to start at the southern work vehicle yard. Press C to switch to the driver view. Drive straight ahead between the yellow stripes to clear the six-metre practice lane and earn 15 coins. The status line shows the percentage cleared, and a saved game remembers which parts you cleared. The lane has practice snow in every season. Press Space to switch the discharge between sides.
- **Collect concrete.** Choose **Concrete mixer** in the vehicle menu or find **Concrete plant** on the map. Stop straight under the loading chute and wait for the drum to fill. Follow the new marker to the construction site after loading. Stop straight in the marked bay to unload and receive a delivery receipt. A progress bar tells you how long to stay stopped while loading or unloading.
- **Visit the warehouse.** Choose **Warehouse** on the town map to see forklifts, pallet racks and a roller conveyor. From the middle aisle beside the yellow forklift, press **Space** (controller **A**) when the job prompt appears. Drive the forklift straight with **Up/Down**, raise or lower the forks with **Right/Left**, and press **Space** to pick up or set down a pallet. On controller, use the left stick and **A**. On a tablet, use the arrow pads and tap **✓** to start or transfer a pallet. Move three pallets to earn 15 coins. Press **F** (controller **X**) to leave. The loading prompt is farther inside the hall. Walk toward the loading door along the middle aisle for the unloading prompt.
- **Drive the bulldozer.** Choose **Bulldozer** under **Work vehicles** to start at the construction site. Steer while stopped to turn the tracks in opposite directions and pivot in place. In snowy weather, follow the marker and drive forward from the bay to clear the construction exit. The job earns 15 coins and a receipt.
- **Reversing warning.** Work vehicles, ambulances and fire engines give a repeating double beep when moving backwards. At the construction site, the concrete mixer also gives this warning as it backs towards the formwork.
- **Return the ice cream crates.** In **Free exploration**, stop the ice cream van outside the kiosk on Station Avenue to collect two empty crates. Drive west along the same street and park in the bay marked **Ice cream depot**.
- **Change tyres at the garage.** Select **Fuel and tyre service** on the town map, stop beside the **Tyre service** sign and choose which tyres to fit. Summer tyres slide more and take longer to stop on snow. The game remembers the tyres fitted to each vehicle.
- **Repaint your car.** On the town map, choose **Sjöstaden Garage** for the automatic door nearest Parkgatan on Verkstadsgatan, or **Paint workshop** for the open booth beside the tyre rack. Follow the yellow lines and select **Choose paint colour** once stopped. Both workshops share the same saved colour for each supported car. Pick **Original paint** to restore its factory finish. The tow bay beside the tyre rack repairs cars delivered in the recovery jobs. After unloading, follow the arrows through the north driveway onto Station Avenue.
- **Drive the gullwing coupe.** Choose it under **Cars**. The silver coupe shows its gullwing doors raised when parked and closes them when you get in. Press **C** to switch between the driver’s seat and the outside camera.
- **Drive the vintage car.** Choose it under **Cars** or get in at the depot visitor parking.
- **Drive the supercar.** Choose it under **Cars** or get in at the depot visitor parking.
- **Drive the classic sports car.** Choose it under **Cars** or get in at the depot visitor parking.
- **Drive the off-road vehicle.** Choose it under **Cars** or get in at the depot visitor parking.
- **Drive the grand tourer.** Choose it under **Cars** or get in at the depot visitor parking.
- **Drive the motorhome.** Choose it under **Leisure vehicles** or get in next to the recovery truck at the depot.
- **Tow the Airstrim Globetour.** In **Leisure vehicles**, choose **motorhome with caravan**. The caravan starts coupled to the motorhome in the eastbound lane of Station Avenue. Accept the camping job on the phone and follow the arrows to the pitch beside the aviation museum. Pull forward until both the motorhome and caravan are inside the pitch, then stop with the trailer nearly straight.
- **Drive the all-terrain vehicle.** Choose it under **Leisure vehicles** or get on at the depot visitor parking.
- **Drive the long-nose truck with its semitrailer.** Choose it under **Work vehicles** to start in the eastbound lane of Station Avenue, or board it beside the warehouse. Take wider turns so the trailer has room to follow. Accept the freight job on the phone to load two pallets, then deliver medical supplies to the clinic and marine equipment to the marina. The trailer gets lighter after each delivery.
- **Drive the family estate from inside.** Press **C** to switch between the driver’s seat and the outside camera. **Continue** restores the saved view.
- **Drive the rally coupe from inside.** Choose **Rally coupe** under **Cars** and press **C** to switch between the left-hand driver’s seat and the outside camera.
- **Deliver parcels in the pickup truck.** Choose the pickup under **Work vehicles**, open the phone with **T** and select **Take a job**. Pick up two parcels at the square and watch them ride in the bed. Deliver them to the health centre and marina. Open **Delivery receipts** on the phone to read either receipt again.
- **Make the morning flour run.** Choose the tow truck in **Free exploration** and set the clock to **Day and night**. Stop beside the square between 5 a.m. and noon to load three flour sacks. Stop outside the bakery opposite the fire station to unload them. Your delivery receipt is in the phone.
- **Bring a cake to a birthday party.** Walk up to the pink box at the bakery door and carry it to the party table in the square. The host opens the lid when you arrive.
- **Find the moon rabbit.** Look on the pavement outside the sweet shop. Carry the lost figurine to the counter in the clothing shop to hear the owner's thank-you.
- **Spend your first coins.** Park near Station Avenue, press **F** to get out, then walk to the pizzeria or sweet shop. Use **Tab** to choose what you want and **Enter** to buy it.
- **Visit the villa district.** Choose **Villa district** on the town map to find the houses beside the tram tracks on Workshop Street. The arrows lead into an empty driveway. Set the season to **Winter** and the time to **Night** to see the lights along the roofs, fences and garden trees.
- **Visit Glasgården.** Choose **Glasgården** on the town map. Walk through the entrance on Station Avenue to reach the hall and the two ground-floor shops.
- **Visit the shopping centre.** Choose **Shopping centre** on the town map and park by the pedestrian crossing. Both glass entrances open as you approach on foot. Walk through the hall to visit the two cafés, bookshop and toy shop.
- **Visit Toy Harbour.** Find the shop on the town map or walk along Station Avenue past the hot dog stand. The window displays a wooden train, building blocks and a teddy bear. You can buy all three inside.
- **Play boule by the canal.** Follow the signs from the ferry to the gravel court. Press **F** by the throwing circle to join. On your turn, aim with **←** or **→**, use **Tab** to choose a short, medium or long throw, then press **Enter** to throw. Try to land closest to the small yellow ball.
- **Watch two trams meet.** The trams run on separate tracks in opposite directions. In automatic service, they meet at Västra torget and Verkstadstorget. The platforms sit between the tracks. Board or drive the tram on the outer track.
- **Drive the emergency doctor’s car.** Select **Emergency doctor SUV** under **Emergency vehicles**, or walk to the marked emergency doctor SUV at the hospital and press **F** to get in. Use the same driving controls as for the other road vehicles.
- **Choose a tram seat.** Walk through an open platform-side door or press **F** on the platform. Walk along the aisle with **W/S** and turn with **A/D**. Click a nearby empty seat, or press **C** (the camera button on touch screens / **Y** on a controller) to choose a seat in any of the three cars. Occupied seats are unavailable. Choose **Stand in the aisle** to get up. The camera and sound listener stay inside with you. Press **F** to step off at an open station.
- **Drive the Tvärbanan tram.** Press **F** while driving to request to get off, then drive to the next station. You step onto the platform when the doors open.
- **Cross the canal on Lotten.** Walk down the steps and follow the jetty to the end gate. When Lotten docks, the bow or stern gate opens and lowers its ramp. Walk aboard, explore the saloon, climb the stairs to the promenade deck and visit the wheelhouse. Walk back through the open gate to step ashore; Lotten waits while someone crosses the ramp. **F** remains a boarding shortcut and requests the next stop during the crossing.
- **Take the motorboat.** Choose **Motorboat** on the town map and follow the arrows to the wooden pier on the east quay. Press **F** to board or step ashore when the boat is stopped at the pier. On the motorboat or police boat, press **C** or **Y** on a controller to switch between the helm view and the chase camera. Press **R** to return the boat to its berth.
- **The great duck launch.** Board the regular motorboat and choose **The great duck launch** on the phone. Slow down by the orange marker beside the police landing to collect 1,000 rubber ducks. Follow the town map to the buoy and stop nearby. Watch the counter as the ducks spread across the water.
- **Patrol the canal.** Select **Police boat** on the town map (**F5**) for directions to the east quay parking bay, then follow the arrows on foot to the pier with the police sign. Press **F** to board the police boat. Choose **Take a job** on the phone, press **Space** or the controller’s **A** button, or tap **✓** while stopped in tablet mode to start a patrol. The orange ring on the town map shows your next checkpoint. Slow down at each buoy, then return to the police pier to earn 15 coins. Press **F** when stopped at the pier to step ashore, or **R** to return the boat to its berth.
- **Visit the southern quay.** Follow the promenade past the police pier to the timber restaurant and its terrace. The restaurant lights switch on at night. Two larger vessels are moored on opposite sides of the canal, and the glass tower stands behind the promenade.

![Driving an ambulance through Harbor Town](docs/screenshots/driving.png)

## Around town

Street signs at junction corners use the same names as the turn directions, in the selected language. Look for the blue address plaques beside building entrances and at the roadside for villas, parking areas and other sites.

In **Free exploration**, press **F5** or select **Town map**. Type part of a street name in **Search streets** to filter the list. Accents are optional. If a street name has one typo, the map can suggest a close match. If there is only one suggestion, the map selects the street for you. You can also type the house number together with the street name. For a unique match, the map selects both, even if the street name has one typo. Choose **Find address** for directions to the property’s street frontage. Reopen the map to see the selected address and its diamond marker. Choose **Cancel route** to stop address guidance. Enable **Show street names with turn arrows** in Driving settings to see the current street between turn instructions.

![Aerial town map with destination markers and a route to the garage](docs/screenshots/model-survey/stadskarta-flygbild.jpg)

| Bus 74 by the school | Garbage truck passing the fuel station |
| --- | --- |
| ![Red city bus driving past the school](docs/screenshots/bus-school.jpg) | ![Green garbage truck on the road beside the pumps](docs/screenshots/garbage-truck-station.jpg) |
| **Crossing the high bridge** | **Riding past Västra torget** |
| ![White track sports car crossing the canal bridge](docs/screenshots/sports-car-bridge.jpg) | ![A rider on a blue moped in the western district](docs/screenshots/moped-west-square.jpg) |

**Cutting the grass at the picnic meadow**

Your mowing progress in the meadow is saved with the trip.

![Orange ride-on mower at work on the grass](docs/screenshots/mower-meadow.jpg)

[Browse the full vehicle gallery](examples/README.md).

## While you play

A hard crash can stop your vehicle and make smoke rise from the engine. Wait for the tow truck's phone call. The tow takes you to the garage, where you can continue in the same vehicle.

| To do this | Press |
| --- | --- |
| Get in or out of a vehicle | F (or enable F3 in Driving settings) |
| Return to a safe spot if you get stuck on foot or in a vehicle | R |
| Help at a mission stop | Space |
| Jump on foot | E |
| Raise or lower the camera on foot or in an external vehicle view | Hold **Page Up** or **Page Down** |
| Save an elevated front three-quarter screenshot | **Shift+F12** |
| Open the phone | T |
| Turn the radio on or off | J |
| Skip to the next song, when available | N |
| Pause or resume | P (or enable F7 in Driving settings) |
| Quit | F10 (or F8 in Driving settings), then confirm |

After more than 20 seconds standing still, the camera slowly circles your vehicle or Axel or Alma on foot. Move or adjust the camera to return to your usual view.

Screenshots are saved in **Pictures/Harbortown Rollabout**. The game shows the complete saved path or a save failure in the driving footer. The normal camera returns after the image is captured.

Under **Settings → Driving**, you can choose Backspace for recovery, 0 for jumping, 9 and 3 for camera height, or F2 for the phone.

In **Free exploration**, press **F5** or click **Town map**. The map uses a north-up aerial image rendered from the game world, with live position, destination and route markers. Click a place, use **Tab** and **Enter**, or press the shortcut for a destination numbered **0–9**. Press **F5** again to close the map and keep your destination. For the pizzeria, choose **9** and walk through the door. For the hot dog stand, choose **6**, park nearby and follow the arrows on foot to the counter.

The radio switches on when you enter a vehicle. It plays songs in your chosen language. If there are none yet, it plays English songs. When switching to German, Spanish, French, Norwegian Bokmål, or Finnish with the radio on, you hear a brief local station announcement over the music.

The game starts in your system language and falls back to English. To change it, open **Settings** and select the globe. You can also change the weather and season there. Turn on **Show more of the city in the distance** in Settings if you want to see farther down long streets. Turn off **Streetlamp shadows** for smoother driving at night. Streetlamps still light the road.

Daniel Nylander made Harbor Town Rollabout for his children. Its Swedish title is **Full rulle i Sjöstaden**. Open **About** at the bottom of the main menu to read about the game and its creator, visit his website or see the audio credits. Tab to the biography’s scrollbar and use the arrow keys, Page Up, Page Down, Home or End to read the longer text.

## Play from source

Development uses the pinned [Godot NG fork](https://github.com/yeager/godot-ng). On Linux, install its editor and matching desktop export templates from the project directory:

```sh
python3 tools/install_godot_engine.py
godot-ng --editor --path .
```

Open `project.godot` and press **F5**. The installer checks the source revision, binary identity and archive hashes in `tools/godot_engine.json`. Engine work stays in the yeager fork; no upstream PRs are part of this project.

Both 30.8 m trams run in the town when you start the game. Board from the platform or choose the tram driving activity. Press **C** while driving to switch between the cab and outside views. Press **F** to request to get off at the next platform.

To drive the 30.8 m tram prototype, run the following from the project directory. Blender builds the local study asset and the preview uses a fresh save directory.

```sh
blender -b --python tools/build_tram_saloon.py -- --full-length-bogie
blender -b --python tools/build_tram_length_study.py
XDG_DATA_HOME="$(mktemp -d "$PWD/.cache/tram-preview.XXXXXX")" \
  godot-4.8 --script res://tools/tram_length_sweep.gd -- --play
```

The preview starts in the driver's seat at Västra torget. Use the usual accelerator and brake controls. Press **F** to request to get off at the next platform.

In the current source version, the western parking area beside the equipment yard has numbered bays and a wide central aisle onto Station Avenue. The ice cream van, food trucks, moped and shopping trike park there. Smaller vehicles stand nearest the entrance, with larger vehicles farther back.

## Help out

Can you sing a radio song in your language, improve a translation or take a test drive? [See how to contribute](CONTRIBUTE.md).

## License

Harbor Town Rollabout is licensed under the [GNU General Public License, version 3 only](LICENSE) (GPL-3.0-only). Third-party components retain their respective licenses.

The city bus engine loop uses a trimmed, filtered and looped excerpt of **Merced The Bus Gillig engine start** by Evan0512. The edited recording is distributed under CC BY-SA 4.0. [Original recording](https://commons.wikimedia.org/wiki/File:Merced_The_Bus_Gillig_engine_start.ogg) · [License](https://creativecommons.org/licenses/by-sa/4.0/)

The Foord Modell T engine loop uses a trimmed, filtered and looped excerpt of **Ford Model T „Tin Lizzy“: Starting the Engine**, recorded by Kathinka Engels for Sounds of Changes. The edited recording is distributed under CC BY 4.0. [Original recording](https://www.soundsofchanges.eu/sound/ford-model-t-tin-lizzy-starting-the-engine-2/) · [License](https://creativecommons.org/licenses/by/4.0/)

The farm tractor uses an edited loop from **John Deere Tractor**, a John Deere 5820 recording by Sami Laaksonen for Werstas. The service vans use an edited loop from **Van Fiat Ducato Turbodiesel**, recorded by Boštjan Troha and Katarina Batagelj for the Technical Museum of Slovenia. Both recordings are trimmed, filtered and looped under CC BY 4.0. [John Deere recording](https://www.soundsofchanges.eu/sound/john-deere-tractor/) · [Fiat Ducato recording](https://www.soundsofchanges.eu/sound/van-fiat-ducato-turbodiesel-engine-running/) · [License](https://creativecommons.org/licenses/by/4.0/)

The police motorcycle uses a BMW R 1150 RT boxer engine recording. The Pusch Dakotta uses a two-stroke recording from a Puch-derived TOMOS Colibri Special. Dušan Oblak recorded both engines for the Technical Museum of Slovenia. The recordings were trimmed, filtered and looped under CC BY 4.0. [BMW recording](https://www.soundsofchanges.eu/sound/police-motorbike-engine/) · [TOMOS recording](https://www.soundsofchanges.eu/sound/motorcycle-tomos-colibri-special-d-3/) · [License](https://creativecommons.org/licenses/by/4.0/)

The Vovlo 434, Saav 97 and Multum use passages from a recording of an older compact petrol engine in an Opel Kadett B. The Multum uses the same loop as the Vovlo 434 with its own engine response. Kathinka Engels recorded it at the Opel Museum. The recording was trimmed, filtered and looped under CC BY 4.0. [Opel Kadett recording](https://www.soundsofchanges.eu/sound/opel-kadett-b-running-engine/) · [License](https://creativecommons.org/licenses/by/4.0/)

The wheel loader uses an edited loop of a Komatsu WA470 recorded by Kathinka Engels. The self-propelled snow blower uses the same wheeled diesel recording with its own engine response. The clip was trimmed, filtered and looped under CC BY 4.0. [Wheel loader recording](https://www.soundsofchanges.eu/sound/stuttgart-21-x-wheeled-loader-at-logistics-centre/) · [License](https://creativecommons.org/licenses/by/4.0/)

The long-nose truck uses a recording of an unidentified diesel truck by ibirdfilm. A steady section of the recording was trimmed, filtered and looped under CC0 1.0. [Diesel truck recording](https://freesound.org/people/ibirdfilm/sounds/128160/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/)

Heavy road vehicles use an edited recording of a truck releasing its air brakes by rabbydaw. The clip was trimmed and filtered under CC0 1.0. [Brake recording](https://freesound.org/people/rabbydaw/sounds/504865/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/) The refuse truck uses a separate air-brake recording from a garbage truck by KnapfordMaster98 (CC0 1.0). [Refuse truck recording](https://freesound.org/people/KnapfordMaster98/sounds/192170/)

Passenger-car skids on asphalt use a CC0 1.0 recording of squeaking tyres by RutgerMuller, trimmed, filtered and looped. [Tyre recording](https://freesound.org/people/RutgerMuller/sounds/104026/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/)

The police motorcycle and moped use loganzsound’s recording of a narrow bicycle tyre skidding on concrete for hard-surface slip. It was mixed to mono, trimmed, filtered and crossfaded into a loop. Snow and slush have their own surface sound. [Narrow tyre recording](https://freesound.org/people/loganzsound/sounds/774264/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/)

Heavy road vehicles add a quiet service-brake sound under firm braking at road speed. The recording of a truck slowing down, by tim.kahn, was mixed to mono, filtered, trimmed and crossfaded into a loop. The air release plays separately when the pedal is released. [Truck brake recording](https://freesound.org/people/tim.kahn/sounds/22885/) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)

The BWM Y5 N70i and its blue and silver traffic variants use a BMW M6 recording by Kinoton as a petrol engine substitute. The public preview was trimmed, filtered and looped under CC0 1.0. [BMW M6 recording](https://freesound.org/people/Kinoton/sounds/478597/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/)

The Raggarbil uses a 350 Rocket V8 recorded by jackthemurray. The Chevray G20 and pickup truck use a Chevrolet Corvette recording by kyles as a V8 substitute, with separate engine tuning and horns. Both recordings were trimmed, filtered and looped under CC0 1.0. [Rocket V8 recording](https://freesound.org/people/jackthemurray/sounds/348430/) · [Corvette recording](https://freesound.org/people/kyles/sounds/637184/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/)

The ride-on mower uses a Cub Cadet XT1 engine recording by lakewoodsound, trimmed, filtered and looped under CC BY 4.0. [Mower Main Sequence](https://freesound.org/people/lakewoodsound/sounds/703561/) · [License](https://creativecommons.org/licenses/by/4.0/)

The snowmobile uses a recording of an unidentified snowmobile idling, recorded in Nunavik by kyles and trimmed, filtered and looped under CC0 1.0. [Snowmobile recording](https://freesound.org/people/kyles/sounds/450947/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/)

The tracked excavator uses a recording of an unidentified excavator by SieuAmThanh, trimmed, filtered and looped under CC0 1.0. [Excavator recording](https://freesound.org/people/SieuAmThanh/sounds/770430/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/)

The XC60 police SUV uses a Volvo diesel recording of an unidentified model by aharris4455 (CC0 1.0). The Volva 241 and the 740-inspired A-tractor use an interior recording of a 1990 Volvo 240 DL by j_soundeffects (CC BY 4.0). Both recordings were trimmed, filtered and looped. [Volvo diesel](https://freesound.org/people/aharris4455/sounds/714176/) · [Volvo 240 DL](https://freesound.org/people/j_soundeffects/sounds/639217/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/) · [CC BY](https://creativecommons.org/licenses/by/4.0/)

The Viarello Huntsman uses a small ATV recording by Alex Fitzwater / needle media, trimmed, filtered and looped under CC0 1.0. [ATV recording](https://freesound.org/people/Alex_hears_things/sounds/379915/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/)

The Mino Kuper S and Voksmark Passaro use a 2019 Mini Cooper S recorded with contact microphones by TheLittleCrow, mixed to mono, trimmed, filtered and looped under CC0 1.0. The Passaro uses it as a modern four-cylinder petrol substitute. [Mini Cooper S recording](https://freesound.org/people/TheLittleCrow/sounds/669618/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/)

The motorboat uses an outboard recording by kyles (CC0 1.0). Lotten uses a Rotterdam water taxi diesel recording by LG (CC BY 4.0). Both were trimmed, filtered and looped. [Outboard recording](https://freesound.org/people/kyles/sounds/637203/) · [Water taxi recording](https://freesound.org/people/LG/sounds/90338/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/) · [CC BY](https://creativecommons.org/licenses/by/4.0/)

The police boat uses two edited passages from a Loire outboard recording by nomadas. The second layer is pitched slightly higher to represent the twin engines. The recording was filtered, mixed and looped under CC0 1.0. [Loire outboard recording](https://freesound.org/people/nomadas/sounds/690161/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/)

The bulldozer uses an edited archival idle recording from USC Cinema, digitized by craigsmith and trimmed, filtered and looped under CC0 1.0. [Bulldozer recording](https://freesound.org/people/craigsmith/sounds/438112/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/)

The Merseda Maybar uses an idle recording of a Mercedes 450 SEL 6.9 from 1975 as a luxury limousine substitute. Bram recorded the original. The public preview was mixed to mono, trimmed, filtered and looped under CC BY 4.0. [Mercedes recording](https://freesound.org/people/Bram/sounds/15544/) · [License](https://creativecommons.org/licenses/by/4.0/)

The Merseda SLS and Bentli Continentale use a Mercedes-Benz S63 AMG Coupé V8 as a luxury performance car substitute. They share the loop and have separate horn and engine response profiles. The settling engine sound in marcelweiss’s CC0 recording was mixed to mono, filtered and crossfaded into a loop. [AMG V8 recording](https://freesound.org/people/marcelweiss/sounds/505321/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/)

The Willis Jip uses the idle of an older four-cylinder petrol car, an IZ-412. Mihacappy’s CC0 recording was mixed to mono, filtered, trimmed and crossfaded into a loop. [IZ-412 recording](https://freesound.org/people/Mihacappy/sounds/871128/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/)

The player and rival monster trucks use the rough idle of a supercharged V8 hot rod recorded by Ears68 at Summernats. The CC0 recording was mixed to mono, filtered, trimmed and crossfaded into a loop. [Supercharged V8 recording](https://freesound.org/people/Ears68/sounds/213976/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/)

The rally coupe uses Pól’s CC0 recording of a rally car running at low revs. The recording was filtered, trimmed and crossfaded into a loop. The source does not identify the car model. [Rally car recording](https://freesound.org/people/P%C3%B3l/sounds/385930/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/)

The hooklift truck and other road trucks without a dedicated recording use a truck idle recorded by FreeCarSoundsGaming. The heavy wrecker uses ibirdfilm’s separate diesel truck recording. Both CC0 clips were filtered, trimmed and crossfaded into loops. The recordings are substitutes from the same vehicle category. [Hooklift truck recording](https://freesound.org/people/FreeCarSoundsGaming/sounds/535044/) · [Heavy wrecker recording](https://freesound.org/people/ibirdfilm/sounds/128160/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/)

The roaming food truck and Adrio Matrex motorhome, with or without the Airstrim caravan, use Robo9418’s recording of a 2026 Mercedes Sprinter passenger van as a substitute from the same vehicle category. A steady section of the recording was mixed to mono, filtered and crossfaded into a loop. [Sprinter recording](https://freesound.org/people/Robo9418/sounds/873236/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/)

The Porsje GT5RS uses jerry.berumen’s Porsche 911 boxer engine recording as a substitute for its specific track model. A steady low-rev section was filtered, trimmed and crossfaded into a loop. [Porsche 911 recording](https://freesound.org/people/jerry.berumen/sounds/772802/) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)

The BWM M3 E33 uses ccdff2’s BMW M3 recording. The source does not identify the generation. A low-rev passage was mixed to mono, filtered, trimmed and crossfaded into a loop. [BMW M3 recording](https://freesound.org/people/ccdff2/sounds/343369/) · [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/)

The Aventaro uses a Lamborghini Murciélago LP 670-4 recording by cheesepuff as a V12 sports-car substitute. An even section of the public preview was trimmed, filtered and looped under CC0 1.0. [Lamborghini recording](https://freesound.org/people/cheesepuff/sounds/112075/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/)

The Porsje 917 uses a Ferrari 340 America V12 recording by enginemusic as a period racing substitute. The public preview was mixed to mono, trimmed, filtered and looped under CC BY 3.0. The game retains the 917's five-speed pitch changes. [Ferrari recording](https://freesound.org/people/enginemusic/sounds/43483/) · [License](https://creativecommons.org/licenses/by/3.0/)

The Porsje 911 Turbå ’86 uses a Porsche idle recording of an unidentified model by victormalloy, trimmed, filtered and looped under CC0 1.0. [Porsche idle recording](https://freesound.org/people/victormalloy/sounds/113216/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/)

The taxi uses a Mercedes-Benz taxi recording by chiliwau, trimmed, filtered and looped under CC0 1.0. [Taxi recording](https://freesound.org/people/chiliwau/sounds/772234/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/)

The ice cream van uses an idle recording of a 2018 Ford Transit van by Joe F, trimmed, filtered and looped under CC0 1.0. [Ford Transit recording](https://freesound.org/people/joeffl/sounds/842194/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/)

The heavy recovery truck uses a Mack diesel recording by itinerantmonk108. The hooklift truck and other road trucks without a dedicated recording use a separate diesel truck recording by Wesley West. Both recordings were trimmed, filtered and looped under CC0 1.0. [Mack recording](https://freesound.org/people/itinerantmonk108/sounds/864821/) · [Hooklift sound source](https://freesound.org/people/wesleywestmusic/sounds/680686/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/)

The street sweeper uses an edited recording of a sweeper in Le Mans by SamuelGremaud, trimmed, filtered and looped under CC0 1.0. [Recording](https://freesound.org/people/SamuelGremaud/sounds/536957/) · [CC0](https://creativecommons.org/publicdomain/zero/1.0/)

### The runaway rubber duck

Board the police boat and choose **The runaway rubber duck** on the phone. Drive close to the duck to attach the towline automatically. Return to the police pier and slow down as you dock. There is no time limit, and you can replay the mission from the phone.

### Ice cream for a snowman

Choose **Ice cream for a snowman** on the phone while driving the ice cream van in free exploration. Follow the arrows to the square. Stop by the snowman and open the phone to add three scoops of snow, one at a time. You can also try strawberry and see what happens.

### Heavy recovery

Choose **Heavy recovery truck** under **Work vehicles**. Open the phone and select **Take a job**. Follow the destination marker and stop near the bus or truck. The game helps line up the recovery truck and extends the lift arm. Wait for the vehicle to attach, then drive to the marker at the recovery yard. Stop there to drop it off. The jobs recover a bus first and a truck second. The light control switches on the orange warning beacon.

### The stubborn toy car

Choose **The stubborn toy car** on the phone while driving the tow truck in free exploration. Follow the arrows to the square. Stop near the toy car and choose **Winch up the toy car**. The bed tilts and the winch pulls the car aboard. You can keep driving with the toy car on the bed or replay the mission.

### Bucket truck

Choose **Bucket truck** under **Work vehicles**. Open the phone with **T** and select **Crane truck jobs**. Follow the arrows, stop at each destination and choose **Raise the work basket** on the phone. The truck lines up along the street when the work area is clear. Once the basket is in position, you can change the bulb, retrieve the kite from the tree or fetch the ball from the café roof. The stabilizers and basket fold away automatically after each job. There is no time limit.

### Pancake emergency

Choose **Pancake emergency** on the phone while driving the ladder truck in free exploration. Follow the arrows to the café and stop. Choose **Raise the ladder**, then **Flip the pancake** when the basket reaches the roof. The ladder folds away after landing.

### Cushion party with the monster truck

Choose **Cushion party** on the monster truck's phone. The truck moves to the start of the race area. Drive through the three cushion piles and continue straight up the ramp to land on the giant sofa. You can reverse and try a pile again whenever you want. Choose **Cushion party** again for another run.

### Evening parade

Drive a road vehicle in free exploration and choose **Evening parade** on the phone. Drive to Västra torget, Lindparken and Verkstadstorget, and honk once at each marked stop. You can visit them in any order. Open the phone again to choose the fire engine or ice cream van as the lead vehicle. The camera follows the convoy while tram passengers dance in their seats. Choose **End the parade** on the phone to resume driving immediately.

### Headlight flash and vehicle sounds

Press **L** or the **Flash headlights** control to flash the high beams. Auxiliary roof and front lights follow the high beams.

Road vehicle and traffic engine sounds vary with vehicle type, mass, speed, acceleration and load. Emergency vehicle engines remain audible with the siren off. Engine volume follows the game's engine audio setting, and horns differ by vehicle class.

Blue lights illuminate nearby ground, vehicles and other objects in the dark. Their spill follows the flash pattern and stays steady in calm mode.

The racing sports car has a distinctive engine sound and can reach a configured top speed of 320 km/h. Gentle driving limits it to 30 km/h. Its engine sound follows the game audio settings. Press **C** to switch between the driver seat and the exterior camera.

Development vehicle: choose **Armoured police vehicle** under **Emergency vehicles** to drive the armoured police vehicle. Its siren and blue lights start off. Use the usual light, siren, camera and enter/leave controls.

The work vehicle gallery includes **Three-axle hooklift truck**. Use its phone activity to take a container job, follow the arrows to a bay, then stop to load or unload. **Hooklift truck** keeps its own container jobs in the separate western yard. Interrupted work resumes from a settled pickup or loaded state.

### NVIDIA DLSS

On a supported NVIDIA RTX desktop, choose **Settings → Graphics → NVIDIA DLSS** and a **DLSS quality** mode, then restart. Once DLSS is active, switch between Quality, Balanced, Performance, Ultra Performance and DLAA without restarting. DLSS handles anti-aliasing while active. Hardware support is checked at runtime with automatic fallback. The SDK includes DLSS 4.5 models; actual activation and RTX performance still need hardware verification. Frame generation and DLSS 5 are not implemented.

**NVIDIA Image Sharpening (SDR)** is an independent, optional scene filter. Try 25% first. It also works on AMD hardware. It leaves the HUD alone and skips HDR output. The default and performance preset leave it off. See the [rendering checks](docs/test-reviews/nvidia-live-scaling.md).
