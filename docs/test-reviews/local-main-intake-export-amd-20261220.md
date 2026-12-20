# Local verification of Harbortown main d07e3284

- Source: exact `git archive d07e3284` in `/home/yeager/.cache/intake-d07/game`; active game and engine untouched, with 331 existing dirty entries.
- Engine: installed pinned Godot NG `4.8.stable_harbortown1.harbortown.a1e61e917`; fresh absolute XDG data, config and cache paths. Import exited 0 (`import.log`).
- Linux and Windows cross-exports exited 0 (`linux-export.log`, `windows-export.log`). Linux EXE: 88,253,728 bytes, SHA-256 `ec55948e254bec1f41a0644c8d070c8fda3521af67b67439a0abd69244cb0010`. Windows EXE: 78,196,736 bytes, SHA-256 `abd0a1534c8bc291a3f69419a947b8952289075451fc793b2f64680b09e5f6d1`. Shared PCK: 484,989,868 bytes, SHA-256 `c201afa5832255dd9af13cf9c7aa77d63ef32aca8ca43509b16e47e82ca91e89`.
- A cache-only menu smoke helper reached the graphical menu after 186 rendered frames, then held it for 120; exit 0. `menu.png` SHA-256 `b688cd54393b292318f20cecee4f929c6945d3ef715fc4396331b292d715848d`; visually inspected, controls and vehicle cards intact. Log `menu.log`.
- Exported Linux executable completed separate graphical 120-frame smoke, exit 0 (`linux-run.log`).

All artifacts and logs are under `/home/yeager/.cache/intake-d07/`. Windows was cross-exported but not run. No Windows FPS or release claim follows. Menu smoke does not view the intake fixture; its day/night graphical review is in `docs/model-reviews/intake-light.md`.
