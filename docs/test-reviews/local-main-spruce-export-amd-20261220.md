# Local verification of Harbortown main 63d231be

- Source: exact `git archive 63d231be` in `/home/yeager/.cache/spruce-main-63/game`; active game and engine untouched.
- Engine: installed pinned Godot NG `4.8.stable_harbortown1.harbortown.a1e61e917` with fresh absolute XDG data, config and cache paths. Import exited 0 (`import.log`).
- Linux and Windows cross-exports exited 0 (`linux-export.log`, `windows-export.log`). Linux EXE: 88,253,728 bytes, SHA-256 `ec55948e254bec1f41a0644c8d070c8fda3521af67b67439a0abd69244cb0010`. Windows EXE: 78,196,736 bytes, SHA-256 `abd0a1534c8bc291a3f69419a947b8952289075451fc793b2f64680b09e5f6d1`. Shared PCK: 484,996,532 bytes, SHA-256 `135630113df8a776b1a93c0349fd6ea64b67296610329230e91e1df65df382e6`.
- A cache-only menu smoke helper reached the graphical menu after 165 rendered frames, then held it for 120; exit 0. `menu.png` SHA-256 `3d187986f75550dc0025b60151e6fceea180ceabf40c17b053251978c4b73a42`; visually inspected, controls and vehicle cards intact. Log `menu.log`.
- Exported Linux executable completed separate graphical 120-frame smoke, exit 0 (`linux-run.log`).

All artifacts and logs are under `/home/yeager/.cache/spruce-main-63/`. Windows was cross-exported but not run. No Windows FPS or release claim follows. Menu smoke does not view the spruce; its seasonal graphical review is in `docs/model-reviews/spruce-star.md`.
