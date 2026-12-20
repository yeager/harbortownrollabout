# Tipper selector atlas test correction — AMD Linux, 2026-12-20

The tipper delivery scenario still asserted that its menu button pointed directly to `tipper_thumbnail.png`. The vehicle gallery now uses `menu_gallery_atlas.png`, with one 256 × 128 region per entry. On exact game main `df96dcdc` with the locked Godot NG `a1e61e917` editor, the old assertion failed before gameplay with “The tipper does not have its own vehicle selector image.” The assertion now checks the atlas path and the tipper's own indexed region.

The corrected scenario ran to completion twice from the same exact archived game with the updated test file and fresh absolute XDG profiles: ordinary keyboard mode and `--tablet-controls`. Both loaded one gravel bucket, drove to the drop-off, resumed during unloading, and awarded one reward. This repairs a stale scenario gate; it does not change a menu image, gameplay, frame rate, or Windows behavior. The wider gallery scenario already checks that all atlas regions are unique and nonempty.

Logs: `/home/yeager/.cache/current-main-profile/tipper-before.log`, `tipper-keyboard/run.log`, and `tipper-touch/run.log`.
