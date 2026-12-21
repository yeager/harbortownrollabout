# Station benchmark night fixture correction — 2026-12-21

The committed `tools/station_frame_times.gd` labels `--dry-night` but sets `day_phase=.27` (about 18:29). Its 180-frame CSV recorded darkness `0.7273` and the end image retained a bright evening sky. Those earlier results are dusk measurements. This isolated fixture patch moves `--dry-night` to phase `.5` (midnight), adds `--dry-dusk` at `.27` for old comparisons, updates the option conflict check and output labels, and allows warning lights with either fixed dry mode. No game runtime or engine source changes.

The candidate was run with pinned Godot NG build 2 on AMD X11/OpenGL Compatibility using fresh absolute XDG profiles. Twelve-frame `--dry-night` and `--dry-dusk` smoke runs each exited zero with no logged script error. Their printed labels were `dry midnight` and `dry dusk`; CSV darkness was `1.0000` and `0.7273` in every respective frame. This validates the fixture labels and lighting phases, not FPS. The longer midnight A/B/B/A evidence is in [full-night A/B report](full-night-build1-build2-abba-amd-20261221.md).

Candidate script: `/home/yeager/.cache/build2-dark-abba/candidate/tools/station_frame_times.gd`. Diff: `station_frame_times-dry-night.patch`. Logs and CSVs: `smoke-dry-night/` and `smoke-dry-dusk/`. Active repositories were untouched.
