# Café cinnamon rolls

The original six rolls measured 310 mm across, with the bottom 15.5 mm
inside the board. The underside of the board sat 2.5 mm above the worktop.
The separate cinnamon strips had upward normals even on the curved sides.
The original display scored S45 D40 C55 M45 L35 I40, minimum 35/100.

## Reference and scale

The [Dabas supplier sheet](https://www.dabas.com/productsheet/07321573770286/pdf#page=6)
lists a 90 × 98 × 32 mm unit. It is sold frozen. The display uses the
midpoint of those widths and allows extra crown height for a baked roll.
The [spiral and sugar photograph](https://cheese-mania.ru/news/2026/03/29/1995.html)
informed the toasted ridges and scattered white crystals. The raised edge,
rounded corners and aluminium of the [Nordic Ware quarter sheet](https://www.nordicware.com/products/naturals-bakers-quarter-sheet/)
informed the pan. No brand marks or source artwork were imported.

The 332 × 234 mm pan rests on the worktop. Each 94 mm roll has a flat
foot on the 2 mm floor. The spiral lowers the actual crown by up to
3.5 mm and darkens the groove. A local random generator places 27 sugar
crystals on the high areas without changing the gameplay random sequence.
The six instances use different rotations. Beyond 4 m with a 0.5 m margin,
a simpler silhouette replaces the detailed mesh.

## Mesh checks

Rebuild from the project root with Bob 1.3.1.

```sh
bob eval --strict --out environment/cafe_tray.glb tools/cafe_tray.bob
bob inspect environment/cafe_tray.glb
```

Bob reported closed meshes with zero boundary or non-manifold edges
for the 236-triangle pan and both roll meshes exported from Godot
surface arrays. The detailed roll has 1,560 triangles, including its
sugar, and the distant roll has 120. The crystals intentionally enter
the dough. The tray and rolls together cost 9,596 triangles up close
and 956 at distance before instancing across passes.

## Visual review

The new proportions, separate sugar grains and folded edge improve the
display to S70 D70 C70 M65 L65 I75, minimum **65/100**. The crust still
lacks pores, the glaze and crystals share a roughness value, and the six
silhouettes repeat. More variation in proofing and browning would help.

The pinned 26443087b build passed `tests/kiosk_and_shopper.gd` headless
and graphically. The test checks the imported pan bounds and floor, the
six roll positions and mesh budgets at both distances, the contact plane
and the spacing between rolls. The graphical run also reads each transform
back from the renderer. The same test exercises purchasing, eating, saving
and returning to the parked vehicle.

## Comparison

A separate pinned comparison captured all six pairs and printed its
completion marker but stalled at shutdown. It was stopped and omitted
from the timing results. The repeat used local Godot NG e6772c032 on
integrated Radeon, Linux Wayland, Compatibility at 960 × 760. The same
city scene included both variants with only one active render layer at
a time. The camera, traffic and game clock stayed fixed within each pair.

The street view follows 60 initial steps and 360 throttle steps at 60 Hz
with seed 74. The second view looks towards the tray from the counter.
Each view used two sets of eight blocks in old/new/new/old then
new/old/old/new order. Each block settled for eight frames and measured
12 frames. Times are medians of the four block means per version per set.

| View | Draw calls | Primitives | Set 1 ms | Set 2 ms |
| --- | ---: | ---: | ---: | ---: |
| Street | 12,721 → 12,710 | 1,839,281 → 1,836,363 | 81.13 → 74.35 | 73.67 → 78.34 |
| Counter | 640 → 618 | 112,721 → 124,401 | 13.01 → 12.03 | 12.92 → 12.51 |

The street PNGs matched byte for byte. Counter times improved in both
sets despite higher primitive counts up close. The street times were
mixed. These frozen Linux views cannot establish a driving FPS gain.

[Original counter](../verification/cafe-rolls-before.png),
[revised counter at the same camera](../verification/cafe-rolls-after.png),
[night](../verification/cafe-rolls-night.png) and
[close detail](../verification/cafe-rolls-detail.png) matched their
respective pinned captures byte for byte.
