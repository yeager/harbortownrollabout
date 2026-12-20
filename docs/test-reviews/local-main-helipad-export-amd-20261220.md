# Local verification of Harbortown main bb13bd2e

- Source: exact `git archive bb13bd2e` extracted at `/tmp/helipad-main-bb13`; active game and engine untouched (331 existing dirty entries).
- Engine: installed pinned Godot NG `4.8.stable_harbortown1.harbortown.a1e61e917` with fresh absolute `/tmp/helipad-bb13-xdg` profiles and pinned local export templates.
- Import, Linux export, and Windows cross-export exited 0. Logs: `/tmp/helipad-bb13-{import,linux-export,windows-export}.log`.
- Linux EXE: `/tmp/helipad-bb13-export/harbortown.x86_64`, 88,253,728 bytes, SHA-256 `ec55948e254bec1f41a0644c8d070c8fda3521af67b67439a0abd69244cb0010`.
- Windows EXE: `/tmp/helipad-bb13-export/harbortown.exe`, 78,196,736 bytes, SHA-256 `abd0a1534c8bc291a3f69419a947b8952289075451fc793b2f64680b09e5f6d1`.
- Shared PCK: `/tmp/helipad-bb13-export/harbortown.pck`, 484,974,304 bytes, SHA-256 `eb27236e8799ab52085691d607eb2229db29f64c6d08a186729f45d5fa8e7da3`.
- A cache-only copy of the previous committed menu-smoke helper reached the graphical menu after 159 rendered frames and held it for 120 more. Screenshot `/tmp/helipad-bb13-menu.png` (SHA-256 `77528ab6b75e393a53bbdd246abbc17e65433e1dd53287c0beb2d60f7643aba4`) was visually inspected: controls and vehicle cards intact. Log `/tmp/helipad-bb13-menu.log`.
- Exported Linux executable completed separate graphical 120-frame smoke, exit 0. Log `/tmp/helipad-bb13-linux-run.log`.

Windows was cross-exported but not run. No Windows FPS or release claim follows. Menu smoke does not view the helipad; its day/night graphical review is in `docs/model-reviews/helipad-light.md`.
