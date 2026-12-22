# AX40 rear lamp and frame clearance · 22 December 2026

The [A40G photographs](https://almarwan.com/p/AD-0416/2020-volvo-a40g-articulated-dump-truck-ad-416.html) and [Volvo reflector kit AH81004 on page 10](https://www.swecon.se/siteassets/documents/art_utrustningskatalog-_eu_en_21_d.pdf#page=10) guided the paired lamps and outboard reflectors. Dimensions are estimates for the fictional Volva AX40.

On exact main `1c5b6d9c`, a Blender surface sweep first detected bed intersections at 51.8° for the lamp cases, 52.7° for the lenses, 57.1° for their steel supports, 58.3° for the rail flanges and 62.8° for the rear crossmember. The [previous raised view](../verification/ax40-reflectors-raised-20261222.png) shows metal projecting through the floor.

The fixed light assemblies now sit 280 mm farther forward. Lowering the outriggers 15 mm keeps their top edges clear of the red lenses. They still join the cases, frame rails and last crossmember. The rails end 220 mm earlier, retaining both mudflap supports. The last crossmember moves forward 250 mm to align with the outriggers. Bed, hinge, wheel and lamp heights remain unchanged.

A second sweep of the same 691 angles from 0° through 69° in 0.1° steps found no surface intersections between the tipping body and the light assemblies, reflectors, rear rails or crossmembers. The regular Blender test now covers these parts across 6,370 steering and tip poses. These are sampled surface checks. Existing contacts at the hinge bearings and brackets remain outside the test. Two small dark marks high on the raised floor also appear in the baseline capture.

Blender 5.3.1 produced identical GLBs twice. Source and reimport QA passed with 424 and 162 warnings respectively. Triangle count stayed at 87,524 across mesh instances. Godot NG `26443087b` rebaked 268 proxies. Rig, motion, model collision, compound collision, seating, vehicle, driving, tipping and gravel scenarios passed.

Both stop lamps and reflectors remain visible from behind with the bed lowered. The raised bed hides the far cluster at this angle and both clusters in a straight rear view.

![Stowed three-quarter view](../verification/ax40-lamp-clearance-0-20261222.png)

![Raised three-quarter view](../verification/ax40-lamp-clearance-69-20261222.png)
