# Lotten idle camera and gate-aware package test

Native package run [51046405520](https://github.com/yeager/harbortownrollabout/actions/runs/51046405520), exact game `e1fcfc58`, failed the existing `idle_camera` scenario before exports or platform packaging. The fixture tried F boarding with zero time for the new physical gate to open, then incorrectly expected the ferry to be its camera subject. The same failure reproduced locally on pinned Godot NG build2. All new Lotten walking/gate/resume/avatar/bridge scenarios passed in that native preflight; this does not establish a successful package build.

The fixture now waits 0.5 seconds for the modeled gate and asserts that boarding actually succeeded. Its full original car, boat, tram, walking, coupled-vehicle and work-machine checks then pass.

A separate real omission was found in the ferry idle subject: walking and turning locally aboard did not interrupt the orbit while the vessel stayed stationary. The idle camera now tracks the authoritative ferry-local position, heading and avatar scale. It avoids reconstructing that state from world matrices, which introduced cancellation jitter during wave motion in an unpublished candidate. Other tool tolerances remain unchanged. Ferry and lower-landing idle views also use the existing cached bridge solids, preserving sight lines under the north bridge.

![Production idle cameras at both ends, with the trip held while real wave poses advance](../verification/lotten-idle-camera-20261222.jpg)

## Verification

Clean committed-game source composed with main `70cd721e`, pinned engine `26443087b`, fresh absolute XDG per invocation on AMD Linux. The working tree's unrelated edits were excluded.

- Negative control reproduces local walking leaving the old orbit active.
- `ferry_idle_camera` passes walking/turning interruption and rearming at both ends, 480 cached-bridge ray checks, and 1,500 real wave frames per end without false resets.
- The full `idle_camera`, `ferry_passenger`, `ferry_bridge_camera_height` and both-avatar `ferry_boarding_walk` scenarios pass on the final source.
- Four 1280×720 hardware OpenGL/Separate images were reviewed, including the north jetty under concrete. The private observer holds the trip clock while advancing wave poses for 25 simulated seconds before each capture.
- The focused scenario is added to the package preflight. No performance gain or Windows/macOS result is claimed by this functional fix.

Evidence: `/home/yeager/.cache/ht-lotten-walk-main/idle-final-gate.json`, `idle-camera-review/` (including the world-matrix jitter negative control), `hardware-idle-wave-final.log`, and `native-51046405520-failed.log`. The failed run is retained; a corrected-source run must establish package success.
