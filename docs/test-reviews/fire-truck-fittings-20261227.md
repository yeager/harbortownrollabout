# Parked fire truck fittings at the Bakery junction

Use the gameplay code from 635c41e5 with pinned NG 26443087b on AMD Linux. Follow the first 180 steps of the Bakery contact recovery test with a 120-frame render warm-up, fixed noon, traffic seed 74 and a fixed palette. At the endpoint the player was at (−23.396, −0.020, 2.658). Pause and apply the station benchmark's layer removal and restoration check. Both the category and individual parked vehicle sweeps restored their original draw and primitive counters.

Of 16,007 paused draws, parked vehicles contributed 5,668, including 1,437 from the fire engine and 2,010 from the ladder truck. They stood 24.50 and 28.21 metres from the camera. The earlier ladder shadow test only isolated shadow submissions. This trial targets small fittings in both colour and shadow passes.

## Visual screening

A 20 m end range for 975 opaque non-emissive leaf meshes with world bounding box diagonal at most 0.245 m saved 1,567 draws but changed 114 pixels by more than ten channel levels. At 30 m the image matched but savings dropped to 147 draws. Neither range was adopted.

Instead, use the existing parked vehicle batch helper on parts within that size limit in local space, with the parked LOD exclusions for locker hardware, floodlight reflectors, ladder wheels and shutters. The helper combined 78 fire engine meshes into six surfaces and 346 ladder truck meshes into nine. This reduced the paused count to 15,298 but increased submitted primitives from 2,686,019 to 2,699,965. Seven pixels changed, four by more than ten levels. Switching back restored the exact road image.

## Warmed timing

Use the same paused view at 960 × 600, Compatibility, VSync off, private Weston GL/Xwayland, CPUs 6–7 and 22–23. The first pilot had large stalls after the readiness barrier. Exclude it and the subsequent rejected host-pressure trials. Both final series used fresh profiles with identical shader cache seeds, a shared 30 s preflight, separate 8 s settling checks and 32 s process guards. After the barrier, render 120 frames for each version, then 15 settling frames and 60 measured frames per block. A is original and B is grouped. Each block retained focus and the expected final draw count.

| Order | FPS A | FPS B | Median ms A / B | p99 ms A / B |
| --- | ---: | ---: | ---: | ---: |
| ABBABAAB | 60.62 | 62.30 | 16.600 / 16.220 | 23.010 / 24.358 |
| BAABABBA | 56.70 | 56.10 | 17.303 / 17.135 | 26.395 / 28.741 |

Keep the original trucks. The average throughput change reversed and the 99th percentile worsened in both orders. These are held Linux views only. Avoid repeating this selection without new evidence.

## Bay views

Three additional camera positions per truck compared original, grouped and restored states. The third position used the open pumper locker. Between 3 and 69 pixels per view changed by more than ten channel levels. All six restored views matched exactly. These are static checks and do not establish parity during animation.
