# Mouse-button driving hints

Exact game main `9c383f9b` was imported in an isolated archive using pinned Godot NG build 2 (`26443087b`). The driving hint grid now draws a compact mouse silhouette for `LMB` and `RMB`, with the corresponding left or right button highlighted. The mouse-steer hint reuses the left-button icon. Other keycaps and grid sizing remain unchanged.

A standalone graphical review instantiated all three mouse hints and asserted their icon controls (`MOUSE_HINT_REVIEW_PASS`). A fresh-profile 30-frame graphical Bakery drive exited zero, kept the route active, and showed the icons in the actual footer. The [game capture](../verification/mouse-button-hints-20261221.png) was inspected: each button is distinguishable and the labels remain inside the footer. This is a UI change, not an FPS claim. The active dirty worktree was preserved.
