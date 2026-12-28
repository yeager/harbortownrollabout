# Workplace cab visibility and frame cost

The seated driver origin is below the jacket. Adding 55 cm to that origin left the camera 62.72 cm below the face, sometimes below the dashboard. The twelve jobs that use this rig now take the face centre in machine coordinates and move 18 cm forward to clear the portrait. The same point drives the spatial listener. This preserves seat, hand and wheel poses, camera pitch, field of view and outside camera placement.

Paired captures from the running game compare the old camera location on the left with the new location on the right, with the same current glass and operator in both. The fixed camera check used the job's initial position and heading, default look direction, 76° field of view and 48 m far clip.

- [Handler, harvester, baler, grader, tree spade and chipper](../verification/workplace-eyes-1.jpg)
- [Tanker, snow groomer, rail machines and both rescue craft](../verification/workplace-eyes-2.jpg)

The view now clears the dashboard on all twelve. The forestry crane still occupies part of the central view and the groomer's blade limits near-ground visibility. These checks cover forward views only. The workplace selection test enters each cab and checks height, forward clearance and audio position.

## Window and wheel geometry

The [handler](../verification/handler-glass.jpg) and [harvester](../verification/forestry-glass.jpg) used transparent closed boxes with both sides drawn. Back-face culling keeps the visible face from either side of each pane and avoids applying the tint twice. The lighter tint makes the operator easier to see. Steering rims retain the original radii and use 32 rings with eight segments each. Visible MeshInstance3D triangles fell from 10,180 to 6,596 and 17,244 to 13,660 respectively, excluding unchanged MultiMesh treads. Draw counts matched in each pair.

Godot NG 26443087b on Linux, llvmpipe Compatibility with shadows, 960 × 760. A is 580ce3f3 and B changes only glazing and rims. Isolated models used ABBA then BAAB, separate processes and fresh XDG paths. Each view warmed for 10 frames and recorded 48 frames moving laterally by 7 mm per frame over a repeating 24-frame track. Each row has 192 samples per variant. Both changes were measured together.

| Machine and view | Mean ms A → B | p95 ms A → B |
| --- | --- | --- |
| Handler rear quarter | 12.75 → 12.02 | 13.78 → 12.97 |
| Handler rear | 10.55 → 9.51 | 11.34 → 10.12 |
| Handler engine side | 15.34 → 14.49 | 16.46 → 16.07 |
| Handler full reach | 6.50 → 6.20 | 7.08 → 6.80 |
| Harvester rear quarter | 11.32 → 10.50 | 12.17 → 11.35 |
| Harvester front quarter | 15.41 → 12.97 | 16.38 → 14.16 |
| Harvester cab side | 21.41 → 14.82 | 23.32 → 16.62 |
| Harvester wide | 7.43 → 7.06 | 7.87 → 7.56 |

A short paused yard check with the handler at full reach and a raised pallet also recorded 23.33 → 21.14 ms from the front quarter and 43.28 → 42.73 ms from behind. Only 16 frames per variant per angle in that check. Moving city FPS, hardware GPU and Windows performance remain unverified. These results do not establish parity with the older, disconnected boom.

The twelve individual job tests, both model tests and workplace selection passed with isolated user data. The gallery checker validated the existing 96 identities and 59 assembled subjects. No scores changed in this pass.
