# Snow blower discharge duct · 27 December 2026

The playable snow blower's discharge chimney was a straight cylinder joined to a rectangular diagonal hood. The [ZAUGG Rolba 500 gallery](https://www.zaugg.swiss/products/rolba/500), [Rolba 1500 gallery](https://www.zaugg.swiss/products/rolba/1500), and [Rolba 500 brochure, page 2](https://www.zaugg.swiss/managed_images/Prospekte/Rolba%20500/2025%20ZF%20R500_EN%20web.pdf#page=2) show continuously formed, swept discharge chutes. This game machine remains an original stylised model, not a dimensional replica.

Bob 1.3.1 now builds a hollow, eight-section swept duct in `tools/snow_blower_discharge.pipe`. It replaces only the two orange chimney and hood meshes. The swivel pivot, turntable, dark outlet, rolled lip, operator, intake and collision setup remain in their original positions. The duct uses the existing orange enamel override. Rebuild with:

```sh
bob eval --strict tools/snow_blower_discharge.pipe --out environment/snow_blower_discharge.glb
```

The strict Bob check reports one part, 166 polygon faces, a valid closed shell and a 0.42 m width. The imported GLB has one mesh, one surface and 222 triangles. The replaced cylinder and hood had two meshes, two surfaces and 252 triangles: one fewer visible surface and 30 fewer source triangles at this part. These counts do not prove a whole-scene frame-time gain.

![Original discharge side](../verification/snow-blower-duct-control-side-day-20261227.png)
![Swept discharge side](../verification/snow-blower-duct-candidate-side-day-20261227.png)
![Original outlet at night](../verification/snow-blower-duct-control-mouth-night-20261227.png)
![Swept outlet at night](../verification/snow-blower-duct-candidate-mouth-night-20261227.png)
![Left swivel limit](../verification/snow-blower-duct-left-swivel-20261227.png)
![Right swivel limit](../verification/snow-blower-duct-right-swivel-20261227.png)

## Verification and limits

The trial started from `main` revision `d107f21b`. Matched, fixed-pose AMD Linux actual-city views show a continuous bend and retain a visible outlet in daylight and at night. The duct remains attached to the existing swivel; the outlet stays visible at both full `±0.4π` limits. City-wide draw counters varied with streaming between captures, so the part inventory above is the reliable cost comparison. The exact outlet target center remains approximately `(0, 1.63, -0.61)` in chute-local coordinates; the existing dark opening and lip were not moved. Pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b` imported the GLB and passed `tests/snow_blower_job.gd` and `tests/steering_rake.gd` with fresh XDG data. No comparable whole-game FPS or Windows performance result is claimed, and a 99/100 likeness score has not been established.
