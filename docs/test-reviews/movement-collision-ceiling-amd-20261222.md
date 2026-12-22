# Current movement collision ceiling — AMD Linux

Exact committed game `7bdc7afd6b4f0b599598036704b3cbc6260e4b01`, pinned Godot NG build 2 `26443087b`, fresh absolute XDG profiles, headless `tools/update_phase_profile.gd -- --samples=240 --drive`, seed 74 and ten warmups. Runs used four non-X3D logical CPUs (8–11). No active source or engine changed. A missing-import initial attempt is excluded; accepted runs followed a completed editor import.

An exact-source control and two diagnostics all exited 0 without errors and reproduced identical player/traffic and tram traces: 20.3757400512695 m displacement, 11 city and four tram road actors; player/traffic SHA-256 `57eba45492079697db94f4c4d7c81f7855c0edf9c8416801bc3e68c535e60459`, tram `f561802d7ff6a5c24899172d0ef8138f5e7d33fb4f35be6ff654b05fb6cab057`.

Contiguous `_drive` diagnostic sections averaged approximately55 µs/step for sweep-bound and obstacle-list preparation, 6.5 µs for trunk/static contacts, 8.2 µs for traffic contacts/release, 5.4 µs for assisted/water contacts and 6.7 µs for height support/dirt. The larger148 µs post-contact section contains wheel/root poses, speed instruments, practice hooks and bridge fitting. Timers include bookkeeping and native work and do not estimate recoverable savings.

These costs do not justify repeated-inverse or collision-query cache rewrites on this route. The entire preparation section is only an upper ceiling; moving shutters, pedestrians, temporary solids and reindexed obstacles require exact invalidation. Single-cell sorting cannot simply be removed: `_reindex_walking_obstacle` appends moved indices to existing cells, while `_obstacle_slots_in_area` restores numeric obstacle order. Earlier tram sweep/carriageway probes already showed small ceilings, so those loops were not reimplemented.

Decision: no product candidate or graphical timing run follows. This default240-step CPU route is distinct from the600-frame rainy Bakery graphical route; it establishes neither scene-wide ceilings, FPS improvement nor Windows performance. Evidence: `/home/yeager/.cache/ht-movement-7bdc/REVIEW.md`, three accepted logs and `summary.json`.
