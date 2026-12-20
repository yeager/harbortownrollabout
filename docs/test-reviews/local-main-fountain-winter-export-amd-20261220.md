# Local verification of Harbortown main fd9bb356

- Source: exact `git archive fd9bb356` extracted at `/tmp/winter-main-fd9`; active game and engine untouched (331 existing dirty entries).
- Engine: installed pinned Godot NG `4.8.stable_harbortown1.harbortown.a1e61e917` with fresh absolute `/tmp/winter-fd9-xdg` profiles and pinned local export templates.
- Import, Linux export, and Windows cross-export exited 0. Logs: `/tmp/winter-fd9-{import,linux-export,windows-export}.log`.
- Linux EXE: `/tmp/winter-fd9-export/harbortown.x86_64`, 88,253,728 bytes, SHA-256 `ec55948e254bec1f41a0644c8d070c8fda3521af67b67439a0abd69244cb0010`.
- Windows EXE: `/tmp/winter-fd9-export/harbortown.exe`, 78,196,736 bytes, SHA-256 `abd0a1534c8bc291a3f69419a947b8952289075451fc793b2f64680b09e5f6d1`.
- Shared PCK: `/tmp/winter-fd9-export/harbortown.pck`, 484,939,284 bytes, SHA-256 `62d04870b55f8b8b9de4822be5534ee78d61ad2811c0bdfaa5b29a023b856556`.
- A cache-only copy of the prior committed menu smoke helper reached the graphical menu after 165 rendered frames and held it for 120 more. Screenshot `/tmp/winter-fd9-menu.png` (SHA-256 `a6a7556edc0b25677113e9a0f731aed7f9922d9a4867e719883de2e7754b7009`) was visually inspected: controls and vehicle cards intact. Log `/tmp/winter-fd9-menu.log`.
- Exported Linux executable completed separate graphical 120-frame smoke, exit 0. Log `/tmp/winter-fd9-linux-run.log`.

Windows was cross-exported but not run. No Windows FPS or release claim follows. Menu smoke does not view the fountain; its seasonal graphical review is in `docs/model-reviews/field-hood.md`.
