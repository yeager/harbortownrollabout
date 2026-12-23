# Snow blower shape review · 23 December 2026

The playable snow blower was visibly boxy in its menu image and game view. [ZAUGG's Rolba 1500 gallery](https://www.zaugg.swiss/products/rolba/1500), [Rolba 500 gallery](https://www.zaugg.swiss/products/rolba/500), and [Rolba 500 brochure, page 2](https://www.zaugg.swiss/managed_images/Prospekte/Rolba%20500/2025%20ZF%20R500_EN%20web.pdf#page=2) informed the softer engine cover, cab roof, intake casing and discharge hood. The game model is an original stylised machine, not a dimensionally accurate Rolba replica.

The chassis, cab shell, fascia, doors, lamp bezels, intake backplate and cheeks, and hood have rounded panel edges. The power pack is a 24-section curved, tapered loft with a crowned top, convex side shoulder and cutout around the retained rear tyre. A framed access panel, grouped cooling louvres, two cover hinges and a rolled chute outlet lip add visible working detail. The windshield uses twelve shallow curved strips. Wheel positions, cab and driver placement, steering pivots, auger, chute, controls, vehicle bounds and collision setup remain in their prior positions. The direct builder creates 137 meshes versus 133 before, and 12,202 triangles versus 8,736 (+3,466). The in-game fitted model has 143 meshes and 12,274 triangles. The louvres and access-panel frame share one mesh.

The revised model was inspected from front, side and rear in a graphical Godot worksite renderer and in the current game. The driver remained inside the cab, and the auger and wheels were present. The in-use gallery tile `vehicles/snow_blower_thumbnail.png` was rerendered from the current model on a road beside a snowy work site. Bob 0.1.5 was used for a local conceptual rounded-silhouette proxy and watertightness check; the runtime geometry was authored in Godot, not exported from Bob. Astra 6.3 was not available locally.

![Previous snow blower, side view](../verification/snow-blower-baseline-side-20261223.png)
![Rounded snow blower, matched side view](../verification/snow-blower-candidate-side-20261223.png)

![Revised blower with seated driver in the current game](../verification/snow-blower-candidate-game-side-20261223.jpg)

## Verification and limits

Pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b` passed the script parse check, the snow-clearing job and save/resume test, and the steering test. The final X11 OpenGL Compatibility held-view A/B/B/A run measured 120 focused frames per block at a fixed camera and daylight setting. Baseline median frame times were 26.2735 and 25.7985 ms; the second revision measured 26.2415 and 26.6390 ms. The revised scene used twelve more draw calls and 6,980 more primitives. The paired medians show no repeatable frame-time change in this short Linux view. Moving gameplay, different hardware and Windows performance remain unmeasured. Material richness and exact real-machine likeness remain below a 99/100 target; the shape pass primarily improves the silhouette.
