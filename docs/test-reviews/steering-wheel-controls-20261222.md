# Calibrated steering wheel and pedal controls

## Scope and implementation

Candidate based on clean main `038beba7`, built in an isolated cache workspace. Its main-script patch does not touch the player-position assignment or site-machine dispatch; integrate it with subsequent main changes rather than replacing that script wholesale.

Settings → Gamepad now offers one saved wheel/pedal setup for road vehicles. Steering captures centre and both endpoints; each pedal captures released and pressed positions. Device identity is GUID plus name, with independent axis selection and dead zones. Asymmetric steering, inverted pedals and explicit shared-axis combined pedals are normalized without changing vehicle physics. Combined pedals cannot describe simultaneous accelerator and brake presses. Keyboard controls and a separate ordinary gamepad remain usable; braking takes priority over wheel acceleration and preserves the existing stop/release/press-to-reverse behavior.

An active mapping must resolve uniquely. Connection changes, focus loss, pause, configuration and seat transitions disarm the wheel until steering is centred and pedals released. Rearming reads current physical values for axes that have not emitted a new event; unchanged centred steering and released brakes do not require a wiggle. A held accelerator cannot rearm. Settings are stored separately from player profiles in `user://wheel-controls.cfg`; invalid calibration is rejected and save failures are displayed.

Identified wheel devices are excluded from generic gamepad actions, including when wheel driving is switched off. Forget wheel and pedal setup explicitly restores ordinary gamepad handling. Unconfigured devices retain the existing Godot gamepad behavior. Duplicate indistinguishable identities are excluded but cannot drive. Wheel buttons are consumed rather than assigned to menu or gameplay shortcuts.

InputMap event removal releases native action state for every device. Rebinding therefore replays eligible currently held physical key/gamepad inputs through native input events, excluding mapped wheels. Exact replay event IDs suppress duplicate gameplay shortcuts; unrelated real keyboard events queued during hotplug remain processed. Physical release clears the replayed state. Scene exit restores the original action map.

## Verification

Pinned Godot NG `26443087b`, binary SHA-256 `634b19fa0e10c9b5b45c70616bc1f9ac7cb19741391d2479644ec9637dfba252`. Fresh isolated XDG profiles, headless CPU affinity 8–11:

- `wheel_controls`: normalization/inversion, explicit combined axes, malformed records, persistence, reconnect/reordered IDs, ambiguous identities, neutral rearming, other held gamepad preservation and release, Off/Forget routing.
- `wheel_driving`: actual `game._process` dispatch, gradual throttle/steering, keyboard steering override, simultaneous brake priority, stop/release/reverse, focus/pause and unchanged-neutral-axis rearming, disconnect pause, keyboard fallback and separate gamepad, no replayed light shortcut or swallowed buffered keyboard press.
- `wheel_settings`: actual widget signals, device/axis/endpoint capture, saved reload, all seven locales, wrapping, missing-device state and action-map cleanup.
- Existing `gamepad_controls`, `settings_localization` and `mouse_steering` scenarios pass.
- Unmapped-wheel negative control fails the actual road-throttle assertion. Event-only rearming negative control fails specifically because unchanged steering/brake axes prevent arming. Neither is counted as a pass.
- Localization check passes: all six translated catalogs contain 1,126 translated messages; 25 new keys include all supported catalog languages.

Software graphical review used a separate headless Weston/pixman compositor and Mesa llvmpipe with three worker threads on CPUs 8–11, at a 1120×820 root viewport. All 12 English/Swedish/German/Finnish top/middle/bottom captures were inspected: settings fit without horizontal overflow, long device names fit or clip within their selector, explanatory text wraps, and capture buttons flow into rows. Vertical scrolling remains intentional. This establishes UI correctness only, not hardware GPU performance.

Retained private evidence: `/home/yeager/.cache/ht-wheel-controls-038/`, logs `rearm-*.log`, `rearm-final-driving.log`, `negative-rearm-event-only.log`, `handoff-negative-unmapped.log`, `ui-review.log`; rendered captures in `ui-final-data/godot/app_userdata/Axels Utryckning/wheel-ui/`.

## Limits

No physical steering wheel or pedals were available for acceptance testing. Device axis exposure and identity depend on OS/driver mappings; the UI exposes the pinned engine's ten axis slots, not a promise that a device exposes ten usable axes. Native Windows/macOS hardware acceptance remains pending. Force feedback is not implemented. Boat, tram and work-site machine controls retain their existing inputs. Synthetic events verify software behavior, not physical hardware compatibility.

## Root composition on current main

The candidate was composed onto `8e4b1a38` with a narrow main-script patch, preserving workplace dispatch, gallery tests and the player-position guard. Root reran wheel controls, actual-loop wheel driving, wheel settings, existing gamepad controls, mouse steering and seven-language settings on this composed source; all passed. Catalog additions were appended without reformatting existing translations. The shared per-axis caption is now “Axis dead zone”, including all six translations. With subsequent DLSS captions, each catalog contains 1,133 translated messages. The physical-hardware and force-feedback limits above remain unchanged.
