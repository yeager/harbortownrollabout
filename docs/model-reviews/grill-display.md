# Hot dog stand display

The [roller grill photo](https://www.rollergrill.com/) informed the exposed
sausage ends and mustard wave. The [bread reference](https://www.snapcalorie.com/nutrition/zh/hotdog_buns_nutrition.html)
shows rolls with a golden crown, pale sides and rounded ends. The food
retains the large proportions of the existing game counter and plate.
No photograph or vendor logo is part of the asset.

The original bread consisted of five scaled spheres. The spare rolls
sank into a tray that sat 5 mm above the worktop. Two ellipsoids on the
serving tray overlapped the sausage. Sixteen straight cylinders met at
angles along the top.

The replacement rolls have a level base and lighter sides below the
toasted crown. The serving roll has two cut faces and a connecting base.
The tray now touches the counter. Three batches hold three spare rolls,
six steel rollers and six sausages, including the serving. The mustard
follows the top of the sausage in one closed, eight-sided tube.

## Build

Run Bob 1.3.1 from the project root and reimport the result in Godot NG.

```sh
bob eval --strict --out environment/grill_mustard.glb tools/grill_mustard.bob
bob inspect environment/grill_mustard.glb
```

Bob reported 268 triangles, no open edges and no non-manifold edges.

## Game checks

The [original counter](../verification/grill-counter-old.png) showed the
cook intersecting the grill. Moving the cook from Z 42.96 to 44.55 puts
both hands [behind the prep surface](../verification/grill-counter.png).
The held item remains a [menu icon](../verification/grill-order.png).
At seven arm angles from 0 to 1.5 radians the icon centre stayed behind
the counter's rear edge. The gameplay test separately exercises the
normal handover tween and all four orders.

Compare the [old serving](../verification/grill-roll-old.png),
[revised roll](../verification/grill-roll.png) and
[view along the filling](../verification/grill-end.png). The first cut
overlapped the 49 mm radius sausage by 0.11 mm at a sampled point. After
lowering two inner profile points by 1 mm, the 91 samples per triangle
passed the clearance check. The test also checks the tray surfaces,
hot roller spacing, toppings and batch counts.

Provisional scores in S, D, C, M, L, I order for the food display rose
from 45, 45, 60, 50, 45, 40 to 65, 65, 70, 60, 60, 70. The minimum
is **60/100**. The cut ends are angular, the bread lacks a crumb texture
and the sausages have identical surfaces.

## Render cost

The changed items went from 33 render nodes and 26,368 triangles to
five nodes and 6,028 triangles. The full-scene counts below include the
cook's new location. The initial food-only trial saved 11 draws at the
station and 56 at the counter but left the sleeve inside the grill.

Linux Radeon Compatibility, Godot NG e6772c032, 960 × 760 under Weston,
seed 74, adaptive resolution disabled. Freeze the city after 60 ticks
and 360 driving steps. Alternate the old and revised parts and cook pose
in ABBA BAAB order four times per camera. Settle eight frames, then
measure 12. Times are medians of 16 block averages per version.

| View | Draws before → after | Primitives before → after | Frame time before → after |
| --- | ---: | ---: | ---: |
| Station | 12,689 → 12,690 | 1,836,174 → 1,825,774 | 73.44 → 74.17 ms |
| Counter | 457 → 423 | 140,202 → 98,010 | 11.95 → 11.84 ms |

The station images matched byte for byte. Timings varied in both
directions across groups. These counts establish a geometry reduction.
Overall FPS and Windows performance remain unverified.

Pinned Linux Godot NG 26443087b passed the headless and graphical
kiosk and shopper scenario. The graphical run also checked the stored
transforms of all 15 instances against the layout used at construction.
