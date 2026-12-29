# Mobile wood chipper

This generic truck-mounted chipper has a rear folding feed hopper, two powered feed rollers, a rotor enclosure and a swivelling discharge duct. The truck has no manufacturer markings.

## References

- [Ufkes truck-mounted chipper](https://www.ufkes.net/index.php/machine/greentec-952-mega-truck-body/?lang=en) — feed equipment and adjustable discharge pipe.
- [Overland woodchippers](https://www.overland-es.com/woodchippers/special/MXRH) — hopper, hydraulic rollers and deflector.
- [Tajfun CUBE](https://tajfun.com/chipper-cube) — drum chipper housing and controlled discharge.

## Model and pivots

`environment/wood_chipper_model.gd` uses the Bob 1.3.1 housing generated with

```sh
bob eval --strict tools/wood_chipper_housing.pipe --out vehicles/wood_chipper_housing.glb
```

The cab roof is shared with the tree-spade truck. The truck faces local -Z. The model returns the truck, boarding and seat markers, steering wheel, front knuckles, six wheel pivots, hopper, two rollers, chute, deflector, feed marker and discharge marker. Wheel pivots rotate around X and have radius metadata. The steering rim spins around local Z. Hopper rotation around negative X raises the rear edge. The rollers rotate around X in opposite directions, the chute rotates around Y, and the deflector around X. The feed and discharge markers follow their moving parents.

## Verification

Bob 1.3.1 strict evaluation passed. The Linux executable was checked against the [official release checksums](https://github.com/Bndrwe/bob/releases/tag/v1.3.1). The regenerated housing retains 252 vertices, 444 triangles and identical position sets and bounds. Triangle indexing and normals differ from Bob 1.2, and the 1.3.1 output was reviewed in the AMD OpenGL in-game view. Pinned Godot NG import passed for the 1.3.1 export. A headless probe instantiated the actual housing and checked the runtime bounds and pivot structure. In-game graphics and activity acceptance are tracked by the workplace integration.

## Formed folding feed hopper — 2026-12-27

The [Ufkes 952MEGA truck-mounted chipper](https://www.ufkes.net/index.php/machine/greentec-952-mega-truck-body/?lang=en) documents a raisable infeed table, and the [Schliesing 235 MXRH photograph](https://www.overland-es.com/datasheets/special/Schliesing-Data-Sheet-235-MXRH.pdf#page=1) shows a flared feed hopper. The game used three zero-thickness planar panels. Bob 1.3.1 now generates a single GLB mesh with three thick, slightly crowned panels. The existing pivot, side and rear rim, safety bar, feed marker, roller opening and collision envelope are unchanged. This is a generic interpretation, not a dimensional copy.

`tools/wood_chipper_hopper.pipe` strictly evaluates to three watertight genus-zero components, 84 triangles versus six on the three flat panels (+78). Its 2.09 m outer mouth and 1.61 m depth include the new panel thickness, extending at most about 17 mm beyond the old surface while retaining the truck collision bounds. Pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b` imported the GLB and passed `tests/wood_chipper_job.gd` and `tests/workplace_selection.gd`. The hopper was also inspected at its resting angle and a raised −0.6-radian pose.

Matched AMD OpenGL Compatibility actual-city views show the deeper front lip and continuous sloping tray, including in the raised pose: [rear control](../verification/wood-chipper-hopper-control-rear-day.png) · [rear candidate](../verification/wood-chipper-hopper-candidate-rear-day.png) · [angle control](../verification/wood-chipper-hopper-control-angle-day.png) · [angle candidate](../verification/wood-chipper-hopper-candidate-angle-day.png) · [raised control](../verification/wood-chipper-hopper-control-raised-day.png) · [raised candidate](../verification/wood-chipper-hopper-candidate-raised-day.png) · [night control](../verification/wood-chipper-hopper-control-angle-night.png) · [night candidate](../verification/wood-chipper-hopper-candidate-angle-night.png). With scene processing paused for count parity, control and candidate draws matched at 14,339 rear day, 10,067 angle/raised day, 10,798 rear night and 7,943 angle night. Submitted primitives rose by 234 in day views and 156 in night views, reflecting render passes. The three formed panels retain a visible join when raised. These counts do not measure moving gameplay or Windows FPS, and full 99/100 model quality remains open.

## Infeed and rotor enclosure

[Original left and revised right](../verification/chipper-infeed.jpg). The Ufkes and Overland references above guide the infeed arrangement. The ten floating slats extended 235 mm beyond the front of the housing even before its corner radius. A shaded panel with four fasteners and five slots per side fits on the flat cheek. The slots have no physical depth. The wear along the feed bed is an artistic estimate. Side plates now connect both shafts to the housing. The bottom roller formerly pushed its top surface toward local +Z, away from the rotor. Both contact surfaces now move toward local −Z. The job test checks the first 50 ms of each of three feeds as well as driving, discharge, completion, restore and reset.

Detail rises from 55 to 60 and materials from 45 to 50. Shape 65, color 65, likeness 60 and integration 75 remain unchanged. Overall **50/100**. The folded transport pose and cab attachments need separate review.

Linux Godot NG 26443087b Compatibility, llvmpipe eight workers, isolated fixture, 960 × 760 before cropping. Original, revised, revised, original with six settling and thirty timed frames per block. Repeat captures within each state were identical. [Cab inspection with shadows disabled](../verification/chipper-wheel.jpg) checks the steering rim at 48 by 12 subdivisions. Exterior views include shadows.

| View | Draws both | Original primitives | Revised primitives | Original ms/frame | Revised ms/frame |
| --- | ---: | ---: | ---: | ---: | ---: |
| Rear quarter | 248 | 82566 | 69286 | 16.69 | 16.67 |
| Cooling panel | 62 | 16548 | 17124 | 16.66 | 16.66 |
| Feed bed | 136 | 45736 | 37768 | 16.65 | 16.68 |
| Steering rim | 13 | 6172 | 3132 | 16.65 | 16.68 |

The supports cost primitives when the steering rim is culled. Timing stayed near 16.67 ms throughout. No measurable frame rate improvement in this test.

## Feed and discharge

[Matched cycles](../verification/chipper-cycle.jpg) at 0.60, 1.10, 1.55 and 2.25 seconds, original left. The Ufkes and Overland references above informed the feed and discharge arrangement. The game uses a fixed working gap. Previously the rollers were 330 mm apart with a tooth envelope about 372 mm across. Now the two shafts are 730 mm apart, clearing the 340 mm logs on their 0.16 radian slope. The feed cheeks and bearings follow the raised upper roller. Machined teeth and textured bark replace flat colours. The cut ends use open-backed discs. Material and the provisional overall minimum rise from 50 to 55. Cab finish and folding hardware remain incomplete.

The existing 2.5 second action stages and lifts the bundle, feeds it through the rollers and hides the trailing ends inside the housing. Loading is assisted without a visible loader. Chips begin after the leading ends enter the rotor housing. Each of the 28 chips travels once over 0.65 seconds from the aimed outlet while the chute can return independently. The pile grows as chips arrive. The flight is a visual approximation without obstacle collision.

Godot NG 26443087b passed workplace selection and the three-bundle job including opposing roller directions, throat clearance, stream timing, partial pile, interrupted recovery, rewards, restore and reset. Linux llvmpipe Compatibility at 960 × 760 compared the complete cycles in the paused timber yard with matching cameras, operators hidden, seed 74 and 45 m far clip. ABBA BAAB, five settling frames then 50 steps of 50 ms per block, 200 measured frames per variant. Mean frame time was 36.73 → 37.05 ms and mean job update was 102.93 → 107.23 microseconds. The visual correction has a small measured cost. No speedup is claimed.

## Cab clearance

The [truck-mounted chipper reference](https://www.trekkerweb.nl/artikel/355525-ufkes-greentec-962-houtversnipperaar-op-een-man-tgs-28.480-pk/) informs the separation between cab and equipment. The [municipal cab](municipal-cabs.md) closes the door gaps and adds enamel and supported steering. Narrower steps now sit behind the front tires. The squared pillars and simplified wheel arches still need work. Materials rise to 60 and the provisional minimum reaches 60/100.

![Original left and revised right](../verification/chipper-cab.jpg)

The Linux wood_chipper_job scenario passed on Godot NG 26443087b, including a 5 cm clearance check against wheel mesh bounds at neutral and both steering limits. Matching isolated llvmpipe Compatibility views went from 114/110/63/106 to 108/107/59/103 draw calls. Gameplay FPS remains unmeasured for this change.
