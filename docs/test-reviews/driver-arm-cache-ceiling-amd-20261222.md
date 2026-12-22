# Driver arm cache ceiling — rejected

Exact committed game `038beba7dbc496f633c41d71edde696f347a94cb`, pinned Godot NG build 2 `26443087b`, isolated archive, fresh absolute XDG profiles and non-X3D CPUs 8–11. Active source and the preserved old worktree were read-only. No GPU benchmark was run.

This tree's `_pose_driver_arms` has a hidden-driver guard but lacks the unchanged-rim/shoulder cache described in the earlier pedestrian review. A new conservative opt-in candidate cached exact local rim/shoulder inputs, grip parameters, node identities and output transforms, with uncached fallback for broken inheritance and nonconformal carrier transforms. It left the original grip/seating solve unchanged.

A seeded 240-step source drive observed 251 visible calls, 250 unchanged local inputs and about 17.7 µs/call in the original solve. The candidate's preliminary complete guard cost about 13.6 µs/call. These sequential instrumented observations establish only a small arithmetic ceiling, not a repeatable timing gain. Both avatars, 14 vehicles, driving/steering, bridge pitch, parameter/output mutations and checkpoint resume passed 356 reference comparisons; maximum arm mesh-bound-corner/palm deviation was 30.5 µm. Route traces matched. Test-only counters confirmed skipped solves, and cache-off controls failed the expected cache assertions.

Before graphical escalation, observers counted actual `NOTIFICATION_TRANSFORM_CHANGED` callbacks on all six visible arm meshes of the default ambulance driver in the real SceneTree. Each run used ten warmups and 120 manually advanced game updates, pumping real process frames to flush notifications.

| State | Cache off | Cache on | Player displacement |
| --- | ---: | ---: | ---: |
| Held | 720 callbacks | 720 callbacks | 0 m |
| Moving | 720 callbacks | 720 callbacks | 5.66030120849609 m |

Every mesh received exactly 120 callbacks in every run. Player pose traces matched within each pair: held `f31eef9e972510609a6f6636931a8f82efe2932f571609d5d93bad5b63405ec2`; moving `1ae3c094b66b730164c91d9da5facccea81b2467c11ea68878e3d36413bdaef1`. `_drive` unconditionally assigns `ambulance.global_position = pos`, so the carrier still propagates transform changes through the arm subtree even while held. The hypothesized reduction in native transform callbacks did not occur.

Decision: reject this multi-input cache on the demonstrated ceiling; no product patch or hardware A/B follows. Callback counts are not GPU/FPS measurements and do not establish Windows performance. Evidence and the rejected prototype remain at `/home/yeager/.cache/ht-driver-cache-038/`, especially `REVIEW.md`, `notifications-summary.json`, four notification logs and `game/tests/driver_arm_notifications.gd`.
