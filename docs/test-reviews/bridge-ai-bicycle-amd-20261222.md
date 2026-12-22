# Live bicycle AI contact on both bridges — AMD Linux

The previous bridge probe covered a four-wheel pickup on its natural south circuit and a forced north route. This follow-up selected a distinct two-wheel bicycle rider from live traffic on exact game main `4287dec8` and advanced it through the real `_update_traffic` path. Both bridge traversals were **synthetic route placements**, because this rider has no natural bridge circuit in the current route set. They do not prove all naturally routed traffic is free of the reported flying problem.

Godot NG build 2 (`26443087b`) imported an isolated main archive with fresh absolute XDG data, config and cache paths. Each crossing recorded 789 bridge frames and 1,578 tyre-to-road samples. Maximum absolute vertical gap was 0.0108 m, at x=49.62 on the approach just before the span, for both the south and north bridge. No bridge-span lift was measured. The 1280×720 views show both wheels on the road.

![Two-wheel AI on the south bridge](../verification/bridge-ai-bicycle-south-20261222.png)

![Two-wheel AI on the north bridge](../verification/bridge-ai-bicycle-north-20261222.png)

The local probe log and remaining frames are under `/home/yeager/.cache/hb-bridge-other/`. No collision or traffic code changed. Other rigs, natural north traffic, and the precise reported incident remain open.
