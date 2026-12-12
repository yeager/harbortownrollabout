# Unchanged pedestrian and gait poses — 2026-12-12

The gait now compares final local positions, Euler vectors, limb transforms and bone quaternions before setting them. Arm Euler components are assigned together. Ambient pedestrian headings and positions likewise avoid identical assignments. Comparisons use the actual float32 Vector3/Transform3D representation, not an approximate threshold. Animation equations, movement, collision decisions and sitting behavior are unchanged.

## Exact comparisons

Cache-only fixtures recorded the preceding source before editing and compared the revised source against those records with exact equality:

- 960 complete gait records across Axel and Alma: all descendant transforms, skeleton bone poses and gait state match during rest, walking, settling, running, reverse, pushing, tuck and crouch, including variable delta.
- Selected body/limb local-transform notifications fell from 19,929/19,940 to 16,583/17,552. The first 60 standing steps fell from 1,560/1,571 to 0/973. Alma's second phase inherits settling state; this is not a claim that every standing character generates zero writes.
- 24 ambient actors / 1,471 descendant nodes / 240 complete hierarchy states match exactly. Root notifications in the four phases fell from 2,280/2,254/2,220/2,220 to 120/1,174/1,156/1,180. Phases cover zero delta, ordinary updates, larger delta and an ambulance obstruction.
- Existing `tests/player_gait.gd` passed planted-foot, counterrotation, running, grip, footstep and quay/pontoon checks for both characters.

The actual graphical game rendered walking and settling at rest for Axel and Alma; all four captured views were inspected. `tests/tram_passenger.gd` passed again, including all 63 selectable seats, camera/listener tracking, walking, checkpoint resume and alighting.

These counters describe writes to the probed nodes, not all scene notifications or engine BVH time.

## Normal driving observation

An old-source scratch project froze main.gd and walking_gait.gd at 53807489f while sharing unchanged assets. The actual Radeon Renoir / Compatibility driving fixture used normal callbacks, traffic, audio and HUD with identical fixed settings. The baseline had 283/283 focused gameplay intervals, median 101.82 ms / p95 124.00 ms; the revised run had 391/391, median 75.41 ms / p95 86.36 ms. Both actually moved about 20 m and completed without recovery. Entry intervals (28,191.72 / 1,149.93 ms) were excluded.

This is one sequential pair with strongly different startup behavior, not a balanced repeated timing experiment. Host/warmup variability remains substantial; the difference cannot be attributed entirely to this edit. Frame times are still poor and Windows RTX 4060 performance remains unresolved. The default-on change is justified by identical results and fewer redundant writes, not a portable FPS claim.

## Additional rejected experiment

With experimental seat instancing enabled, disabling transform notifications only on its 688 invisible source parts was also tried in four-block paired interior/exterior captures. All 640 samples were focused and both final image pairs had zero changed pixels. Interior frame median changed 70.1935 to 69.269 ms, exterior 36.8945 to 37.779 ms, despite lower rendering setup medians. No source change or default activation was retained; whole-frame results were mixed. This does not justify disabling notifications on ordinary renderable nodes.

Evidence remains local under `~/.cache/harbortown-tests/`: `gait-pose-write-{before,after}-20261212.log`, `pedestrian-pose-write-{before,after}-20261212.log`, both binary reference records and fixture scripts; `player-gait-guard-20261212.log`, `gait-live-{before,after}-20261212/`, and `tram-seat-notify-20261212/`. No release packages changed.
