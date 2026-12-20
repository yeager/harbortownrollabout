# Local Flakväx oil connections main export, AMD Linux, 2026-12-20

Published game main `5ca3a23c` was archived to an isolated cache project and imported with pinned Godot NG `a1e61e917` under fresh absolute XDG paths. The AMD X11 graphical menu ran for 120 rendered process frames, exited 0 and its image was reviewed (SHA-256 `bf14271a97024d386543335ab3e36a39fd5f1046765827b88c435b977bd6071b`).

| Local artifact | Bytes | SHA-256 |
|---|---:|---|
| Linux ELF | 88,253,728 | `ec55948e254bec1f41a0644c8d070c8fda3521af67b67439a0abd69244cb0010` |
| Windows PE | 78,196,736 | `abd0a1534c8bc291a3f69419a947b8952289075451fc793b2f64680b09e5f6d1` |
| Linux/Windows PCK (identical) | 484,813,308 | `5681a3c5745217e77ea9b3a8c29df9095b7317abcffe6993400a9fc2b92cc850` |

The first export attempt could not find templates in the fresh XDG profile. The installed pinned template directory was then linked inside that isolated profile; both Linux and Windows exports passed. The Windows package used the local open-source UCRT cross template, and D3D12 DLL hashes matched `tools/godot_engine.json`. This verifies packaging, not Windows execution or performance. No release was made. Evidence: `/home/yeager/.cache/harbortown-main-5ca3a23c/`. The active dirty worktree was not used for export.
