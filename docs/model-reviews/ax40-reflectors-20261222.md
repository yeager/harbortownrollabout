# AX40 rear road reflectors · 22 December 2026

The [Swecon Volvo articulated hauler options catalogue](https://www.swecon.se/siteassets/documents/art_utrustningskatalog-_eu_en_21_d.pdf#page=10) shows kit AH81004 with a round red disc on a dark bracket near a wheel and lists A40G compatibility. The [Volvo CE parts catalogue](https://marketplace.volvoce.com/as/category/products-and-parts/options-accessories/lighting-parts/reflectors/0ZG6M000000fxWfWAI) lists rear reflector hardware compatible with A40J. The AX40 takes its dimensions and placement from the game model. Each 114 mm disc sits on a dark mounting plate outboard of the fixed stop lamp. The new parts reuse the polymer and lens materials. The discs are decorative. The [Bob workflow](https://github.com/Bndrwe/bob) still supplies cab and step assets. The builder uses Blender cylinders and bevelled boxes for these parts.

## Clearance review

GPT-6.3 Astra reviewed the first candidate and found that the bed crossed the discs above the lamps from 45° to 66° of tip. The old motion test omitted the new parts. The revised test includes both fixed discs and their mounts among the obstacles for the tipping body. A separate Blender surface check sampled 691 angles from 0° through 69° in 0.1° steps. No new part crossed the bed, its sides or the camera. Each disc touches only its bracket, which joins the existing lamp case. The four parts stay within the vehicle’s 3.40 m width.

The rear views were compared with the exact `6489124d` GLB. The existing lamp supports still intersect the raised bed in both versions. This review covers the reflector addition only.

## Build and verification

Blender 5.3.1 produced byte-identical GLBs in two independent builds. There are 50,324 triangles counting each GLB mesh once and 87,524 counting all node instances, an increase of 304 under either convention. The file still has 77 meshes and 15 materials. Source and reimport QA passed with zero errors and 424 and 162 warnings respectively. Godot NG `26443087b` baked 268 collision proxies. The updated 6,370-pose Blender sweep passed. Godot passed the closed-model collision, compound collision, seating, driving and tipping scenarios.

![AX40 rear three-quarter view](../verification/ax40-reflectors-20261222.png)

![Reflector beside the left stop lamp](../verification/ax40-reflectors-close-20261222.png)

![Rear view with the bed raised 69 degrees](../verification/ax40-reflectors-raised-20261222.png)
