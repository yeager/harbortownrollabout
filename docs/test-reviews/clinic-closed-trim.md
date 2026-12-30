# Clinic window trim

Keep the imported [clinic profiles](../model-reviews/clinic-whole-building-20261227.md) and their LODs. A trial replacing 188 triangles per piece with 92 lost the imported simplifications. Submitted primitives rose from 12,520 to 19,396 in the close rear view and 8,692 to 16,040 in the far rear view. Discarded.

The retained change shares copies of the anodised and stone finishes with backface culling on 87 closed pieces per clinic. The glass, folded hoods and source materials are unchanged. The clinic_windows scenario checks opposite directed edges, shared finishes, transforms and bounds. Headless and graphical runs passed, as did clinic_canopy and library_approaches including all six western clinics.

[Original left and revised right](../verification/clinic-closed-trim.jpg). Linux Godot NG 26443087b, Compatibility, eight llvmpipe workers at 900 × 720, isolated clinic. Four settling and twelve timed frames per block in ABBA BAAB order and the reverse, 48 frames per variant per view per run. Mean ms and differing RGB pixels out of 648,000 follow.

| View | Run 1 | Run 2 | Changed pixels |
| --- | ---: | ---: | ---: |
| Rear daylight | 32.19 → 30.36 | 34.90 → 33.27 | 1 |
| Front daylight | 38.46 → 32.99 | 23.63 → 21.11 | 4 |
| Rear night | 7.92 → 6.88 | 2.71 → 2.19 | 6 |
| Oblique night | 5.73 → 4.65 | 3.07 → 2.78 | 38 |

Primitive counts matched. Small edge differences recur at both distances. No visible missing frames in the inspected views. These results do not establish city-wide, hardware GPU or Windows gains. The model score is unchanged.
