# Round baler workplace

The generic tractor and baler start at a dedicated hay plot. Collect three windrows while driving, then stop and eject each bale. Q toggles the pickup and E ejects. Controller users can use LB and A. The final bale awards points once.

## Verification

- Bob 1.2 strict evaluation generated the two rounded enclosures. The model review lists the reference sources.
- Pinned Godot NG build 26443087b passed the focused driving, steering, collection, ejection, reward, reset and restoration test.
- The workplace selection regression passed for all eight sites, including pause, phone, exit and profile switching.
- Separate save and resume processes passed for Axel and Alma.
- AMD OpenGL renders were inspected from a close view and an overview. The menu thumbnail is cropped from the in-game render.
- Localization checks passed for all six translated languages.

The comparative frame cost and Windows performance remain unmeasured.
