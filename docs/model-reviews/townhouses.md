# Police yard townhouses

[Four matching views, original left and revised right](../verification/townhouses.jpg) show the yard, opposite street, summer night and winter night. The five homes run west to east at z = −38 m. Numbers 1 and 5 have exposed gables. The rust, sand, pale green, rust and sand finishes repeat by design.

The [Ålstensgatan archive](https://stockholmskallan.stockholm.se/post/6394) and [Stockholm's Grimsta heritage assessment](https://meetingspublic.stockholm.se/welcome-sv/namnder-styrelser/kommunstyrelsen/mote-2024-05-15/agenda/bilaga-miljokonsekvensbeskrivning-kulturmiljo-grimsta-12-solleftegatanpdf-18456?downloadMode=download#page=22) are references for row spacing and repeated house forms. This fictional row has no exact photographic counterpart.

All five score **50/100**. A continuous ridge replaces overlapping roof sections. New street doors, framed glazing, varied blinds and intermittent warm rooms improve the silhouette and night views. Address plaques clear the windows. The plain roof and wall finishes still lack tile and plaster relief. Door designs repeat and the yard fence limits approach. Doors are decorative.

## Linux checks

Godot NG 26443087b Compatibility on llvmpipe with eight workers at 960 × 760. The paused city used a 56 m far plane. Three ABBA rounds per view compared the old and new detail meshes with the revised plaques held constant. Each block settled for four frames and timed six.

| View | Draws before → after | Mean ms before → after |
| --- | --- | --- |
| Yard | 3031 → 2985 | 62.65 → 64.51 |
| Street | 5316 → 5275 | 53.41 → 53.10 |
| Summer night | 1086 → 1061 | 33.63 → 33.75 |
| Winter night | 1051 → 1022 | 54.92 → 55.65 |

Draws fell in every view. Three views took longer on average. No frame rate gain established.

## Shared walls

[West and east ends before and after](../verification/townhouse-ends.jpg). Five 5.3 m shells at 5.4 m spacing left four 10 cm gaps. The inner walls now meet halfway while the outer edges stay at −44.65 and −17.75 m. Two outward-facing triangles close the roof ends in place of five solid prisms. The material score remains unchanged.

The same Linux ABBA protocol compared the two shell designs with identical facade details and fixed occluders. The yard camera moved west to inspect the opposite gable. Draws fell by 6, 7, 4 and 4 respectively. Mean ms changed from 77.83 to 82.45 in the west yard, 61.66 to 59.17 on the street, 35.02 to 34.24 on the summer night and 58.12 to 58.53 on the winter night. Timing was mixed.
