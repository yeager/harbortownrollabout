# Local Flakväx sunblind main export, AMD Linux, 2026-12-20

Published game main `434077b47160172478f38276df07cea1693cf40d` was archived to an isolated cache project. Pinned Godot NG `a1e61e917` imported it with fresh absolute XDG data/config/cache paths. The AMD X11 graphical menu ran for 120 rendered process frames and its PNG was reviewed; image SHA-256 `df4195839511ced8505d413c0d2335ace16048a0862635d82da3e63af9941fd4`. Import emitted only the existing OBJ ambient-light warnings; export and startup had no script errors.

| Local artifact | Size | SHA-256 |
|---|---:|---|
| Linux ELF | 85 MB | `ec55948e254bec1f41a0644c8d070c8fda3521af67b67439a0abd69244cb0010` |
| Windows PE | 75 MB | `abd0a1534c8bc291a3f69419a947b8952289075451fc793b2f64680b09e5f6d1` |
| Linux/Windows PCK (identical) | 463 MB | `436276783d9744bdad9216370babd8f39300a0b0fed090650e7dd65183325962` |

Windows release export used the locally built open-source UCRT cross template. D3D12 DLL hashes matched `tools/godot_engine.json`. This verifies local packaging, not execution or performance on Windows. No release was made. Evidence: `import.log`, `startup.log`, `export-linux.log`, `export-windows.log`, `menu-120.png` in `/home/yeager/.cache/harbortown-main-434077b4/`. The active dirty worktree was not used for export.
