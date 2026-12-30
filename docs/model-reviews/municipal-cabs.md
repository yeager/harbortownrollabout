# Municipal truck cabs

[Tree moving equipment](https://ruppertnurseries.com/large-tree-moving) and [watering trucks](https://brightwaterservices.ca/services/sod-landscape-watering) informed the proportions. See the [spade](tree-spade-20261226.md#blade-steel-and-pickup) and [tanker](watering-tanker-20261226.md#cab-and-steps) reviews for the implements.

The shared cab closes the spade door gaps and rear wall and supports the steering wheel. Both trucks gain mapped roof enamel, mirror faces and inset lamp details. The wheel and spokes turn as one mesh. Both now rate a provisional 60/100. The squared pillars and static mirror surfaces still limit realism.

![Tree spade left and watering tanker right](../verification/municipal-cabs.jpg)

Both job scenarios passed on Linux Godot NG 26443087b. Four matching isolated Compatibility views on llvmpipe showed draw calls falling from 100/92/55/92 to 96/90/53/91 for the spade and 102/100/62/97 to 96/95/58/92 for the tanker. These captures do not establish gameplay FPS or Windows performance.

## Entry step clearance

[Cab-over truck photos](https://www.cn156.com/cms/zhongzhongka/112143.html) and the existing tanker tread informed the shared ribbed step. The tree spade had two sets of supports passing through the front wheels. The new steps attach to both frame rails behind the tires. A first pass put the tanker locker over the rear ribs. Shortening the locker restored clearance.

![Before, tree spade, tanker and chipper](../verification/municipal-steps-before.jpg)
![After, straight ahead and both steering limits](../verification/municipal-steps-after.jpg)

All three job scenarios passed on Linux Godot NG 26443087b. The shared test bounds wheel rotation and steering using vertex distances from the pivot, requires 50 mm longitudinal clearance and probes above each tread through 50 mm beyond its back edge. Draw counts matched in all twelve before and after views on llvmpipe Compatibility. Ratings remain unchanged.

## Split cab mirrors

[Original left and revised right](../verification/municipal-mirrors.jpg). The [split truck mirror assembly](https://www.ebay.com/itm/114171594482) informed the proportions of the upper and lower faces. All dimensions are game design choices. The casing widens from 125 to 224 mm and becomes shallower, with rounded corners. The passenger side turns farther inward. The first fitting cut through the upper glass, so the final arms meet the casing above the glass. The two faces retain the existing steel finish. They do not render a live rear feed.

Pinned Godot NG 26443087b passed tree_spade_job, wood_chipper_job and watering_tanker_job. Rays through the final batched meshes checked all four face centres and outward normals per cab.

Linux Compatibility, llvmpipe with eight workers at 900 × 720, isolated shared cab with chipper batching. Total triangles rose from 3,288 to 3,384. ABBA BAAB, four settling and eight timed frames per block. Mean ms in sheet order changed from 11.12 to 11.29, 9.71 to 10.28, 24.22 to 22.75 and 15.37 to 16.14. Draw counts remained 19, 15, 25 and 48. This is a visual change with a small geometry cost.

## Steering axis and grip

[Original left, revised right](../verification/municipal-wheel.jpg). The old wheel axis pointed downward, nearly perpendicular to the actual column. Derive local +Z from the column end points so the rim faces the driver. The [three-spoke truck wheel reference](https://www.4statetrucks.com/20-inch-3-spoke-painted-poly-blackout-retro-steering-wheel-kit-w-black-sci-horn-button-72-spline-count-03-1500134k07) informed the tapered spokes and raised central horn pad. Retain the game grip radius of 160 mm. The three spokes terminate inside the hub and rim. Reducing the rim to 24 divisions and omitting buried caps lowers the shared wheel to 544 triangles.

[Occupied chipper at both steering limits, straight and turned](../verification/municipal-grip.jpg). The driver's back still has a visible gap to the seat. The pinned Godot NG workplace selection scenario tests the axis, rim edges and both palms at 0 and ±0.48 radians of road steering on all three trucks. The chipper, tanker and tree spade job tests also passed.

Linux Compatibility 26443087b, eight llvmpipe workers at 900 × 720, isolated shared cab with chipper batching. Total triangles fell from 3,384 to 3,224. ABBA BAAB, four settling and eight measured frames per block. Mean ms in sheet order changed from 26.87 to 27.89, 23.27 to 23.86, 30.87 to 29.67 and 28.06 to 29.18. Draw counts remained 29, 22, 55 and 26. No consistent frame-time gain.

## Driver seat

[Before and after](../verification/municipal-seat.jpg) and [occupied cab](../verification/municipal-seated.jpg). The [ISRI high-back seat](https://isri.eu/products/seats-is202340) informed the taller profile and rounded pads. The old backrest began 78 mm behind the jacket bounds. Moving it forward and reclining it 2.5 degrees keeps the seat marker and controls fixed. The dark finish still lacks upholstery detail. Scores unchanged.

The workplace selection test casts a ray through the jacket centre against the batched cab and requires the first surface within 15 mm of the jacket's rear bounds. The tanker, tree spade and chipper passed this check, both grip limits and their individual job scenarios.

Godot NG 26443087b on Linux Compatibility, isolated cab with chipper batching, 900 × 720, eight llvmpipe workers, ABBA BAAB with four settling and eight measured frames per block. Triangles increased from 3,224 to 3,384. Draw counts stayed at 20, 21, 19 and 26 in sheet order. Mean milliseconds changed from 22.43 to 20.46, 23.90 to 24.38, 21.30 to 21.88 and 25.26 to 24.58. No consistent speed change.
