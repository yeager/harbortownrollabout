# Station Avenue kiosk awning

The [Amsterdam chocolate shop](https://www.clinkhostels.com/city-tips/top-places-for-a-hot-chocolate-in-amsterdam/)
informed the red and cream stripes. [Morco's shopfront installation](https://morcoblinds.co.uk/hand-stitched-bespoke-striped-awnings-for-rixo-kings-road/)
and [DM Awning's scalloped canopy](https://m.dmawning.com/sale-8489425-european-stype-outdoor-canopy-awning-aluminium-retractable-window-awning.html)
informed the arms and valance. No external artwork was imported.

The previous 15 overlapping roof blocks and 15 rectangular hems had
no visible frame. The price board obscured the left part of the address.
The plaque now sits on the clear pane above the hatch with the same
frontage, number and language handling. The canopy spans 7.8 m. Its
lowest point is 2.285 m above the shop origin.

Bob 1.3.1 built the enamel frame as a single solid. Its exported mesh
has 234 triangles and no boundary or non-manifold edges. The arms run
from plates at the party walls to a 64 mm diameter front rail.

```sh
bob eval --strict --out environment/kiosk_frame.glb tools/kiosk_frame.bob
bob inspect environment/kiosk_frame.glb
```

The fabric uses the existing weave tile, alternating vertex colours and
a gold border. The same two-sided surface folds over the front rail.
Beyond 28 m with a 2 m margin the simplified fabric retains the width,
stripe count and deepest point of each scallop. It uses the tile's mean
colour and replaces both the fabric and support meshes in one draw.

## Visual review

Compare the [previous frontage](../verification/kiosk-before.png) with
[daylight](../verification/kiosk-after.png) and [night](../verification/kiosk-night.png).
The full address is readable above the right counter in both views.
The [close view](../verification/kiosk-fold.png) shows the woven fold and
side bracket. The [view across the parking area](../verification/kiosk-distance.png)
retains the scalloped outline on the simplified mesh.

Provisional scores in S, D, C, M, L, I order rose from 50, 40, 65, 45, 50, 45
to 70, 70, 70, 65, 65, 75. The lowest score rose from 40 to **65/100**.
The score only covers the canopy and address. The fabric still lacks
edge stitching, the arms are fixed and the reference shops differ in width.

## Cost in the city

Godot NG e6772c032 on Linux, AMD integrated graphics, Compatibility,
960 × 760 under Weston. Seed 74, 360 driving steps at 60 Hz and a frozen
scene. The same camera alternated old and new geometry in ABBA BAAB
order four times. Each block settled for eight frames and measured 12.
Values are medians of 16 block means per version.

| View | Draws before → after | Primitives before → after | Frame time before → after |
| --- | ---: | ---: | ---: |
| Station | 12,710 → 12,689 | 1,836,363 → 1,836,174 | 66.41 → 66.35 ms |
| Kiosk | 657 → 601 | 159,981 → 160,599 | 10.49 → 9.84 ms |

The first full-detail pass added 405 primitives at the station, prompting
the 75-triangle distant version. The final station images matched byte
for byte. The kiosk saved 56 draws, but only three of four groups had
lower median frame times. Station timings varied in both directions.
These results do not establish an overall FPS improvement or Windows performance.

Pinned Godot NG 26443087b passed the street address scenario and the
headless and graphical kiosk scenarios. The graphical run covered the
hatch, purchases, insufficient funds, meals, restoring the save and
returning to the trike. An earlier full-detail trial stalled on Wayland
shutdown after its last check. The final run exited cleanly.
