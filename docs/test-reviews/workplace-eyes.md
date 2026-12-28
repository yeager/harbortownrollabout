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

## Ten more machines

[Original left and revised right](../verification/workplace-glass.jpg) · [Running game from the seat and outside](../verification/workplace-glass-city.jpg)

Closed windscreens and windows now draw one visible layer. The grader's two single-sheet side windows retain a separate two-sided material. Eight steering rims retain their dimensions with 32 rings and eight segments. The hovercraft fan guard is unchanged. Across one instance of each machine, visible MeshInstance3D geometry decreased by 19,264 triangles. The snow groomer and amphibious rescue vehicle only changed glazing.

The isolated test loaded b0cfaccc and revised models into the same process, showing one at a time. Linux Godot NG 26443087b, Compatibility llvmpipe with shadows, 960 × 760, 39° field of view. Each camera followed a 12-frame lateral track at 25 mm per frame. Offsets from the mean closed pane centre were (-2.9, 0.45, -3.3) and (-6, 2.4, -7) metres. ABBA BAAB, four warmup frames per block and 48 measured frames per variant per angle.

| Machine | Close mean ms | Close p95 ms | Wide mean ms | Wide p95 ms |
| --- | --- | --- | --- | --- |
| Round baler | 16.72 → 14.24 | 19.01 → 16.69 | 10.36 → 9.44 | 11.57 → 10.87 |
| Tree spade | 18.59 → 15.12 | 20.27 → 16.67 | 9.88 → 9.48 | 11.38 → 10.70 |
| Wood chipper | 18.57 → 17.52 | 20.39 → 19.40 | 9.74 → 9.26 | 10.48 → 10.39 |
| Watering tanker | 19.10 → 15.82 | 20.51 → 16.91 | 9.91 → 10.22 | 11.98 → 13.09 |
| Road rail | 16.47 → 14.64 | 18.37 → 16.34 | 10.29 → 9.41 | 12.41 → 11.48 |
| Track tamper | 22.07 → 18.38 | 25.01 → 20.70 | 12.70 → 11.27 | 15.88 → 12.86 |
| Snow groomer | 31.64 → 25.10 | 35.83 → 29.29 | 15.17 → 14.14 | 16.78 → 16.58 |
| Amphibious rescue | 14.59 → 13.29 | 17.61 → 15.53 | 9.40 → 9.09 | 11.63 → 11.85 |
| Rescue hovercraft | 15.22 → 14.48 | 17.14 → 16.51 | 9.13 → 8.43 | 11.65 → 10.70 |
| Grader | 13.93 → 12.75 | 15.05 → 13.86 | 9.46 → 9.07 | 10.44 → 10.62 |

The tanker wide view was slower in the first run. A separate BAAB ABBA repeat with eight warmup frames per block and 192 samples per variant per view gave close mean 16.43 → 13.95 ms and wide mean 8.53 → 7.97 ms. Wide p95 improved from 9.52 to 8.55 ms on repeat. No consistent wide-view gain is claimed for that vehicle.

All ten job tests, grader steering and workplace selection passed. The selection test checks closed pane culling and both grader side sheets. The city captures show stationary machines with operators. The chipper and groomer face nearby walls at their initial poses. Active gameplay FPS and native Windows results remain open.
