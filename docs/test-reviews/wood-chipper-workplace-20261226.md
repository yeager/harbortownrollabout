# Mobile wood chipper workplace verification

The mobile chipper is available under workplace activities at the timber yard. Board the cab, drive to a log bundle, stop and press E or controller A to feed it. F exits. Each bundle is processed once. Completing all three awards 30 points.

## Checks

- The pinned Godot NG build passed the focused driving, feeding, discharge, reward, reset and restoration test.
- The complete workplace selection test passed with the new entry and preserved road vehicle IDs.
- Fresh-process save and resume passed for both player profiles.
- All six translations passed `sh tools/check_localizations.sh`.
- AMD OpenGL screenshots showed the truck, rear hopper, chute and log bundles at the dedicated yard. The menu thumbnail is cropped from the in-game render.
- Cutting audio is synthesized by `tools/generate_wood_chipper_audio.py`. The chip stream uses one MultiMesh and is hidden when idle.

Comparative city frame cost and Windows performance remain unmeasured.
