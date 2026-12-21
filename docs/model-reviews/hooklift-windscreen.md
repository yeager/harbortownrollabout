# Flakväx 460 windscreen

The exterior photos on [page 9 of Volvo Trucks’ FMX brochure](https://www.volvotrucks.com/content/dam/volvo-trucks/markets/master/mbc/product_guide_volvo_FMX_Euro3-5_eng.pdf#page=9) and the [FMX front view in Commercial Motor’s copy](https://s3-eu-west-1.amazonaws.com/lacuna2/commercialmotor/media/New%20Volvo%20FMX%20Brochure.pdf#page=9) guided the broad glazing, upright pillars and low parked wipers. Dimensions fit the fictional truck. The windscreen opening grows 24 mm on each side, reducing the front-facing painted strip from 115 to 91 mm at mid-height. The mirror feet, side windows and cab width stay fixed. The two wipers are static.

![Before](../verification/hooklift-windscreen-before.png)
![After](../verification/hooklift-windscreen-after.png)
![Driver and parked wipers](../verification/hooklift-windscreen-front.png)

Built from 3f809c70 with Astra 6.3. Bob 0.1.5 unions the pivot, tapered arm, clip and blade and arrays the two watertight assemblies in tools/hooklift_wipers.bob. Run `blender -b --factory-startup --python-exit-code 1 -P tools/build_hooklift_truck.py` in an isolated copy using Blender 5.3.1 with Bob on PATH. The builder adjusts the donor frame, seal and glass together before saving the Blender source and GLB.

Blender game QA passed for the surround (224 triangles), seal (224), glass (672) and wipers (532). The selected assembly starts 2.025 m above ground because it sits on the cab. The 112 frame-to-seal and 84 seal-to-pane opposing triangle pairs remain to keep each contacting part closed. No z-fighting or floating parts were flagged. Random-colour and wireframe views checked. The GLB grows from 347 to 348 meshes and 124,196 to 124,728 triangles.

Pinned Godot NG 26443087b with fresh absolute XDG directories passed headless import, tools/check_hooklift_fit.gd and the construction_truck_seating, hooklift_drive, hooklift_clearance and hooklift_delivery scenarios. The delivery test deliberately fails one save. Headroom was 169 mm for Axel and 180 mm for Alma. A local probe from each portrait’s pupil centre tested seven lateral positions at three heights through the glass. All 42 rays cleared the surround, seal and wipers. The probe covers these four meshes only. X11 AMD OpenGL captures above show the selected truck. Windows, frame cost and the remaining cab work are open.
