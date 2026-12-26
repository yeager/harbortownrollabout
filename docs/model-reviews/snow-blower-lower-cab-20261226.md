# Snow blower lower cab shell · 26 December 2026

The playable snow blower retained rectangular lower doors after the earlier rounding pass. The independent [ZAUGG Rolba 1500 gallery](https://www.zaugg.swiss/products/rolba/1500), [Rolba 500 gallery](https://www.zaugg.swiss/products/rolba/500), and [Rolba 500 brochure, page 2](https://www.zaugg.swiss/managed_images/Prospekte/Rolba%20500/2025%20ZF%20R500_EN%20web.pdf#page=2) show continuous rounded lower cab and front corners. The game model remains an original stylised machine, not a dimensionally accurate replica.

A closed, curved Blender 5.3.1 shell now replaces the three visible flat lower cab panels. It wraps around the front corners, crowns the side surfaces and raises the bottom edge only 6 cm over the front tyres, retaining coverage over the chassis and wheel area. The door handles moved outward to remain visible. The shell's steering pivots, tyres, operator, intake and collision setup did not move. The editable source is `source_blender/snow_blower_lower_cab/snow_blower_lower_cab.blend`; `make_shell.py` regenerates `environment/snow_blower_lower_cab.glb`. Blender was used because the swept, rounded, one-piece shell needed a controllable closed path and bevel; Bob 1.3.1 is installed but was not used for this particular mesh. Astra 6.3 was not available locally.

The exported shell has zero boundary and nonmanifold edges in Blender. In matched pinned Godot NG OpenGL Compatibility views, the lower corners are softer on both sides, the wheel-area coverage remains orange, and the front and night views show no new visible gaps. Both ±0.6-radian steering poses show no new visible tyre intersection. A cab-region pixel comparison at a >8/255 colour difference threshold changed 17.9% of the left view, 55.0% of the right view and 4.8% of the front view; the large right-side difference mainly reflects the new continuous panel shading. These are visual change measures, not quality scores.

![Previous left side](../verification/snow-blower-shell-control-left-20261226.png)
![Curved left side](../verification/snow-blower-shell-candidate-left-20261226.png)
![Previous right side](../verification/snow-blower-shell-control-right-20261226.png)
![Curved right side](../verification/snow-blower-shell-candidate-right-20261226.png)
![Curved front](../verification/snow-blower-shell-candidate-front-20261226.png)
![Curved right side under reduced lighting](../verification/snow-blower-shell-candidate-right-night-20261226.png)

## Verification and cost

The isolated comparison used exact game revision `2e2f0998917f87abd15de21ebf2b7a764b1bafb5`. The direct builder showed 137 to 135 visible mesh instances. The same-camera viewport reported 137 to 135 visible draw calls and 12,202 to 12,720 primitives (+518). Mesh-array triangle counting returned 12,202 to 13,706, which includes geometry not counted by that viewport sample; the viewport primitives are the relevant frame measure. Pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b` imported the GLB and completed `tests/snow_blower_job.gd` and `tests/steering_rake.gd` in the isolated candidate. A matched driving benchmark and Windows test were not run, so no FPS improvement or Windows performance claim is made. The remaining roof, intake and power-pack proportions still fall short of the requested 99/100 model quality target.
