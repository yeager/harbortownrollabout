# Rear ambulance shadow check

At phase 0.18 with local camera offset (3, 2, 7), disabling all 27 patient fitting casters changed two pixels in the 960 × 600 isolated ambulance view. Maximum RGB deltas were 1, 0 and 2. Two all-on controls and a restored all-on frame were byte-identical. Enabling one caster at a time isolated both pixels to Cabinet drawer_002.

Kept that drawer casting and repeated tools/ambulance_shadow_profile.gd with `-- --isolate` on Linux Godot NG 26443087b, Compatibility, llvmpipe. Four views at phases 0, 0.18, 0.82 and 0.5 matched the full-caster reference exactly in both the optimized and restored states. The remaining 26 fittings avoided 26–52 shadow draws relative to all-on. The fix adds one caster relative to ac5bf141. No frame rate gain is claimed.

The fittings, seating and wheel tests passed. An eight-frame Station smoke run with `--restore-cabinet-shadows` restored 26 casters and completed. All eight software-rendered frames exceeded 33.3 ms.
