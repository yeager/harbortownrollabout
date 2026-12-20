# Local SandCat rear-hardware main export, AMD Linux, 2026-12-20

Published game main `a5aafe90` was archived to an isolated cache project and imported with pinned Godot NG `a1e61e917` under fresh absolute XDG paths. The AMD X11 graphical menu ran for 120 rendered process frames, exited 0 and its image was reviewed (SHA-256 `c4f46236ae7951aed973daf3e960598e789a5e204ea9973c9e5a60f488844a66`). Import, startup and export logged no script errors.

| Local artifact | Bytes | SHA-256 |
|---|---:|---|
| Linux ELF | 88,253,728 | `ec55948e254bec1f41a0644c8d070c8fda3521af67b67439a0abd69244cb0010` |
| Windows PE | 78,196,736 | `abd0a1534c8bc291a3f69419a947b8952289075451fc793b2f64680b09e5f6d1` |
| Linux/Windows PCK (identical) | 484,842,300 | `4553335f2cd334c516495e1e7d2fce5c23fe5b51f6ea74b03c08ada349adfa42` |

Windows release export used the locally built open-source UCRT cross template. D3D12 DLL hashes matched `tools/godot_engine.json`. This verifies local packaging, not execution or performance on Windows. No release was made. Evidence: `import.log`, `startup.log`, `export-linux.log`, `export-windows.log`, and menu image in `/home/yeager/.cache/harbortown-main-a5aafe90/`. The active dirty worktree was not used for export.
