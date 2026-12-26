# Snow blower intake casing · 26 December 2026

The playable snow blower's intake still had tall, rectangular cheeks after the earlier cab and engine passes. Independent reference: the [ZAUGG Rolba 1500 gallery](https://www.zaugg.swiss/products/rolba/1500), [Rolba 500 gallery](https://www.zaugg.swiss/products/rolba/500), and [Rolba 500 brochure, page 2](https://www.zaugg.swiss/managed_images/Prospekte/Rolba%20500/2025%20ZF%20R500_EN%20web.pdf#page=2) show shaped intake housings and rounded edges. The game model is an original stylised machine rather than a dimensional replica.

Bob 1.3.1 now builds a single joined intake casing: two closed side cheeks slope downward towards the cutting edge and meet a rounded backplate. This replaces three separate procedural box meshes without moving the auger, cutter edge, chute, operator or collision bounds. `tools/snow_blower_intake.pipe` is the editable source:

```sh
bob eval --strict tools/snow_blower_intake.pipe --out environment/snow_blower_intake.glb
```

Bob's inspector reports one 656-triangle mesh with three closed components, zero boundary edges and zero nonmanifold edges. The existing game enamel overrides the imported material. Astra 6.3 was not available locally.

![Previous intake, left](../verification/snow-blower-intake-control-left-20261226.png)
![Shaped intake, left](../verification/snow-blower-intake-candidate-left-20261226.png)
![Previous intake, right](../verification/snow-blower-intake-control-right-20261226.png)
![Shaped intake, right](../verification/snow-blower-intake-candidate-right-20261226.png)
![Shaped intake, front](../verification/snow-blower-intake-candidate-front-20261226.png)

## Verification and limits

The isolated comparison used exact `main` revision `51a22539bda5aa2aaede7905ff2f729be65dc5fc`. Same-camera AMD Linux views were reviewed from the front and both sides in daylight, reduced lighting, and ±0.6-radian front-wheel steering poses. The sloped cheeks remain visible, the cutter and auger remain unobstructed, and no new visible gaps or wheel intersections were seen. The matched 960×540 viewport changed from 135 to 134 visible draw calls and 12,720 to 13,064 primitives (+344). A direct mesh-array count changed from 13,706 to 14,050 triangles. In the intake image regions, pixels changing by more than 8/255 were 24.1% left, 14.2% right and 8.3% front; this measures visual change rather than fidelity.

Pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b` imported the candidate and completed `tests/snow_blower_job.gd` and `tests/steering_rake.gd` with fresh XDG data. A second snow-job run using an already modified test save failed, so that run is excluded; the fresh run passed. Whole-game FPS, native Windows performance and a 99/100 likeness score remain unmeasured.
