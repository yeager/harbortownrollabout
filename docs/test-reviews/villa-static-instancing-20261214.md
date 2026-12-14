# Villa static-detail instancing experiment — 2026-12-14

Godot NG 4.8 stable1, OpenGL Compatibility, local Radeon Renoir. The four villa lots have 1,039 eligible opaque details, with 387 theoretically removable repeated submissions within their parent nodes. A local prototype shared immutable box finishes and used the existing static-detail instancer. It grouped 485 source meshes into 99 groups. The running villa scenario passed: four driveways, two accessible approaches, parked-car collisions and summer/winter displays.

A held in-game camera at the villas compared original/grouped/grouped/original in one process, with time stopped, 30 settling frames and 80 samples per block. All four saved 1920 × 1080 screenshots were **pixel-identical**. Draw calls were 3,035 / 2,519 / 2,519 / 3,035. Median frame times were 16.423 / 16.592 / 16.663 / 16.832 ms; p95 was 19.346 / 18.827 / 18.672 / 18.957 ms. Fewer draw calls did not produce a dependable total-frame improvement in this scene. The prototype was removed; the normal renderer and villa materials remain unchanged.

Separate-process screenshots varied in foliage and radio text even for two original-code runs. The same-process comparison above removes that ambiguity. This is a fixed local view, not a city-driving or Windows RTX 4060 result. Raw images and the cache-only harness are under `~/.cache/harbortown-tests/villa-views/` and `~/.cache/harbortown-tests/villa_paired.gd`.

Visual reference checked: [Swedish timber villa with white-trimmed windows, covered porch and picket fence](https://www.husmanhagberg.se/objekt/bromsvagen-39-skansta/OBJ25178_1861374839/). No appearance or geometry was changed.
