# Cache-only sky-mode shutdown leak diagnostic — AMD Linux, 2026-12-20

The active game and Godot NG trees were not edited. A reflink copy of the previously imported clean-main bus-route bisection fixture was modified only under this cache directory. It started with one completed draw, reached the second direct day/night transition before any scene replacement, and exited via the game's normal `_finish_quit(false)`. Both runs used pinned Godot NG `a1e61e917`, X11/OpenGL Compatibility on the AMD workstation, separate fresh absolute XDG data/config/cache profiles, and returned process code 0. No simulation frame or forced draw was added at the diagnostic exit.

| Run | Sky mode at exit | Pending `frame_post_draw` callback | Leak output |
| --- | --- | --- | --- |
| `base.log` | 1 (`QUALITY`) | true | Two GL textures, 349,524 bytes each |
| `restore.log` | 1 before explicit restore, 2 (`INCREMENTAL`) after | true before restore | Same two GL textures and sizes |

`_update_daylight` sets the sky to `QUALITY` for a direct switch and normally restores `INCREMENTAL` on a one-shot post-draw callback. The callback had not fired at the early exit, but explicitly restoring the mode did not free the textures. A missed sky-mode callback alone therefore does not explain or fix this shutdown symptom. The byte size is compatible with a 256×256 RGBA8 full mip chain but does not identify ownership. No product or test fix was integrated. The broader bus scenario still needs a clean full-route graphical pass before treating any candidate as verified.
