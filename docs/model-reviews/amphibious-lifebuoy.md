# Amphibious training lifebuoy

[Matched views](../verification/amphibious-lifebuoy.jpg) compare c55fed09 on the left with the revised marker on the right. The [Lalizas ring photograph](https://www.flak.no/produkter/sikkerhetsutstyr/livboeyer/lalizas-livboeye-solas-med-pH1021851) shows bands following the body and a rope around the perimeter. The [marina asset](marina-lifebuoy-baked-pbr-20261226.md) provides both features with baked albedo and roughness. The yellow training light now attaches to the tube. Its earlier location in the middle left it unsupported.

The recovered marker previously sat at 1.03 m inside the vehicle, below the deck. Both versions of the revised marker share mesh resources. The 760 mm ring replaces the old 900 mm ring without moving the collection target. Its lowest point rests on the [stretcher sling](../verification/amphibious-sling.jpg) at 1.5125 m and the line fits between the straps. The ring follows the vehicle rigidly. No fastening or dynamic rope simulation is shown.

Provisional prop estimate for shape, detail, color, material, likeness and integration went from 45/30/65/40/35/25 to 75/65/75/65/70/65. Overall 25 → 65. The training light is still a simple cylinder. This rates the prop separately from the whole vehicle.

The pinned Linux Godot NG 26443087b Compatibility run used llvmpipe at 960 × 760 with simulation held and the carried state selected for the last two views. The two water views used 100 → 90 and 470 → 461 draws. The two on-board views used 222 → 216 and 293 → 287. Submitted primitives fell by 6,384, 6,288, 6,168 and 4,192 respectively. These counts do not measure frame time.

The separate driving scenario crossed the ramp, recovered the ring, checked visibility after restoring the loaded checkpoint and returned to the apron. It checked the shared tube and line, sling contact within 1 mm, strap clearance, single reward and reset.
