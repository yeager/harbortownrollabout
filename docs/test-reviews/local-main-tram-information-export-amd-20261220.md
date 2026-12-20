# Local verification of Harbortown main 1228a7bf

- Source: `git archive 1228a7bf` at `/tmp/harbor-main-1228`; active game and engine were not edited. Active game still had 331 pre-existing dirty/untracked entries.
- Engine: pinned `godot-ng 4.8.stable_harbortown1.harbortown.a1e61e917`. Fresh absolute Godot profile: `/tmp/harbor-main-1228-xdg`; it symlinks to the already installed pinned export templates.
- Import: exit 0. Log `/tmp/harbor-main-1228-import.log`. Import emitted OBJ/PBR ambient-light warnings; no import failure.
- Linux export: exit 0; `/tmp/harbor-main-1228-export/harbortown.x86_64` (88,253,728 bytes; SHA-256 `ec55948e254bec1f41a0644c8d070c8fda3521af67b67439a0abd69244cb0010`). Log `/tmp/harbor-main-1228-linux-export.log`.
- Windows cross-export: exit 0; `/tmp/harbor-main-1228-export/harbortown.exe` (78,196,736 bytes; SHA-256 `abd0a1534c8bc291a3f69419a947b8952289075451fc793b2f64680b09e5f6d1`). Log `/tmp/harbor-main-1228-windows-export.log`.
- Shared exported pack: `/tmp/harbor-main-1228-export/harbortown.pck` (484,848,000 bytes; SHA-256 `d9cbaf3ece7519876ee7d351e1d510f37f525f11c5cf6aaab44acdf369647251`). Windows D3D12 runtime DLLs are in `/tmp/harbor-main-1228-export/x86_64/`; their SHA-256 values match `tools/godot_engine.json`.
- Graphical Linux source-project menu: splash reached the menu after 169 rendered frames, then held it for 120 further rendered frames; exit 0. Screenshot `/tmp/harbor-main-1228-menu.png` (SHA-256 `1b2433bc67668420e307320db2b4ec79392be278323d2ec4fbcd3c53543d7750`) was inspected: menu, vehicle cards, and controls appear intact. Log `/tmp/harbor-main-1228-menu.log`.
- Exported Linux executable: graphical 120-frame `--quit-after` smoke exit 0 using separate `/tmp/harbor-main-1228-run-xdg`; log `/tmp/harbor-main-1228-linux-run.log`.

The Windows result proves cross-export only; no Windows execution or performance measurement occurred. These local exports are verification artifacts, not a release. No export log contained an error, failure, or warning line.
