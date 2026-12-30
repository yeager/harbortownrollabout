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
