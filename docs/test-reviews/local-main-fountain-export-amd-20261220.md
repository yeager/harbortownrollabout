# Local verification of Harbortown main 863e9389

- Source: exact `git archive 863e9389` extracted at `/tmp/fountain-main-863`; the active game and engine were not edited.
- Engine: installed pinned Godot NG `4.8.stable_harbortown1.harbortown.a1e61e917` with fresh absolute `/tmp/fountain-863-xdg` profiles and pinned local export templates.
- Import, Linux export and Windows cross-export exited 0. Logs: `/tmp/fountain-863-{import,linux-export,windows-export}.log`.
- Linux EXE: `/tmp/fountain-863-export/harbortown.x86_64`, 88,253,728 bytes, SHA-256 `ec55948e254bec1f41a0644c8d070c8fda3521af67b67439a0abd69244cb0010`.
- Windows EXE: `/tmp/fountain-863-export/harbortown.exe`, 78,196,736 bytes, SHA-256 `abd0a1534c8bc291a3f69419a947b8952289075451fc793b2f64680b09e5f6d1`.
- Shared PCK: `/tmp/fountain-863-export/harbortown.pck`, 484,904,028 bytes, SHA-256 `f81b0715bc9a778c6ec875250e649dbd43b9eff9c3e9c38abe0236d826013466`.
- A cache-only copy of the previous committed menu-smoke helper captured `/tmp/fountain-863-menu.png`, SHA-256 `0dd1b9e5cd15284b77e082bda2d48f58721a36cc486de84247ecb2af01ee3642`. Splash loaded in 156 rendered frames and the menu held for 120 further frames; screenshot inspection found its controls and vehicle cards intact. Log `/tmp/fountain-863-menu.log`.
- The exported Linux executable completed a separate graphical 120-frame smoke, exit 0. Log `/tmp/fountain-863-linux-run.log`.

Windows was cross-exported but not run. No Windows FPS or release claim follows. The Linux smoke does not view the fountain; its asset-level Godot graphical check is documented separately in `docs/model-reviews/field-nozzle.md`.
