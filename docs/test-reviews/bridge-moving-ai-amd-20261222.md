# Moving AI bridge contact probe — AMD Linux

Exact game main `53a79724` was extracted with `git archive` under `~/.cache/hb-bridge-live-53a/game` and imported with pinned Godot NG build2 `26443087b`. The active checkout was untouched. A local-only `tools/bridge_ai_probe.gd` started normal free exploration, disabled only the game's automatic `_process`, then advanced the actual AI traffic method `_update_traffic(1/60)` once per rendered frame. It measured each rigged wheel's road-normal contact against `_surface_height` on every frame within both bridge spans. Fresh absolute XDG paths and X11/OpenGL Compatibility produced 1280×720 captures.

The existing ambient route crossed the south bridge at z≈0 with a four-wheel pickup. From a seeded position just before its west ramp, 895 bridge-span frames produced 3,580 tyre contact samples; maximum absolute gap was 0.0000514 m. The existing ambient route set contained no north-bridge crossing, so the same live AI vehicle was assigned a straight synthetic route over the north bridge at z≈−44 while still being advanced by `_update_traffic`. Its 807 bridge-span frames produced 3,228 contact samples; maximum gap was 0.000000852 m. The script exited zero with no script errors. Captures at x≈54/65/78/95 south and x≈54/65/78 north show wheels on the road; the x≈65 images were inspected.

This did not reproduce flying. It adds moving-AI evidence for one pickup and one naturally present south-bridge circuit. The north crossing uses a synthetic route, and other vehicle rigs, routes, traffic interactions, terrain states and Windows rendering remain untested. No product change is justified. Raw `live.log`, captures and isolated script are in the cache directory.

![Moving pickup on the south bridge](../verification/bridge-ai-south-20261222.png)

![Moving pickup on the north bridge](../verification/bridge-ai-north-20261222.png)
