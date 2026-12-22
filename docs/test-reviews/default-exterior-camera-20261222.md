# Higher default exterior camera — 2026-12-22

The untouched road-driving camera is 0.75 m higher, giving a clearer view ahead. The normal road height changes from 6.0 to 6.75 m above the vehicle origin. Chase distance, field of view, vehicle controls and operator audio position remain unchanged. The road-only offset avoids altering cockpit, walking, boat, ferry or workplace views.

The first mouse orbit or PgUp/PgDn adjustment absorbs the displayed offset before applying movement, preventing a downward jump. Explicit custom height assignments retain their previous absolute view. The garage ceiling uses the same blended height, so entering its low camera region stays continuous.

## Verification

Pinned Godot NG build 2 (`26443087bfe952f18f84f3a1973f9c3bd2ad66eb`), isolated Linux user data. Camera source SHA256: `cf7ec38b6bfd26db6eaeb6c6915726c58fd6f405003131b0989fc27ea4472b57`. The focused scenario passes both privately and on the canonical working composition containing the seven new radio recordings. It checks untouched height, mouse/PgUp continuity, explicit custom views, pause/preferences, actual cockpit/workplace modes and the garage blend. Original-main and deliberately stale-ceiling negative controls fail at the intended assertions.

Existing camera_height, idle_camera, ferry_bridge_camera_height, ferry_idle_camera, wash_hall, profile_resume, jumps and gamepad_controls scenarios pass. Tablet controls pass in actual `--tablet-controls` mode; an earlier invocation without that argument only requested the proper mode and is excluded.

Thirty actual 1280×800 software-rendered city images cover before/after compact car, golf cart, moped, ambulance, bus, heavy recovery, semitrailer, dumper, bridge, wash hall, ladder garage and four workplace views. Root reviewed representative road/bridge/interior pairs. The view is higher on roads, vehicles remain framed, and protected interior views remain stable. These are graphical checks, not hardware performance measurements or native Windows/macOS evidence.

![Compact car before and after the default height increase](default-exterior-camera-20261222.png)

Private raw evidence: `/home/yeager/.cache/ht-default-camera-cc0f2e8d/`. No general FPS claim or renderer/default-quality change.
