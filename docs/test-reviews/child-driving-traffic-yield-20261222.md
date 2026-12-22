# Low-speed steering release and traffic yield — 2026-12-22

## Scope

On exact game base `a2a62c9e`, two isolated changes were combined and checked with locked Godot NG build 2 (`26443087bfe952f18f84f3a1973f9c3bd2ad66eb`). The player can make a small sideways move while holding steering and a pedal against static scenery at low speed. A road traffic car touched at parking speed temporarily yields aside, then returns to its lane. Existing high-speed proactive avoidance remains active.

## Safety and verification

- The steering release is limited to 0.025 m per tick and 0.7 m per snag. It runs only with steering and a pedal after a low-speed static stop. Each step checks map bounds, water, scenery, trees, road traffic and nearby people. The budget resets after 0.5 m of clear driving or a vehicle/game change.
- Matched 600-tick X11/OpenGL wall captures moved the ambulance 0.703 m laterally with the release, versus 0.001 m without it, while the wall remained solid. The two captures are retained locally under `/home/yeager/.cache/harbortown-child-recovery/visual/`.
- A live 0.15 m/s player approach first touched traffic at frame 15. The other car moved 0.23 m sideways and 0.32 m forward without overlap, and returned to its lane when the three-second yield expired. The existing lateral clearance sweeps still choose a safe side.
- In a clean combined archive, `low_speed_steering_release.gd`, `contact_yield_probe.gd`, `bumper_contact.gd` and `traffic_network_contacts.gd` passed with fresh absolute XDG directories. The network route covered 480 frames and retained its 23.6664180637163 m endpoint.
- The isolated traffic no-contact A/B/B/A kept the same route endpoint. Wall-clock runs were 8.701/8.513 s for control and 8.698/8.992 s for candidate; this is noisy and does not establish an FPS improvement. Linux evidence does not establish Windows performance.

## Limits

The steering release does not solve all geometry traps. The contact-yield check covers one representative road car; traffic must still obey other clearance, signal and pedestrian rules. Circulation of parked drivable vehicles is being evaluated separately and is not included here.
