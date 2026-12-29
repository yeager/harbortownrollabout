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
