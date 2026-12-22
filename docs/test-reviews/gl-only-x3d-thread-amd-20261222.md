# GL-only X3D launcher recheck — AMD Linux

The startup recovery selected both Safe threading and explicit X11/OpenGL. Its recorded failure was Vulkan Forward+ with Separate, so it did not isolate whether Safe was necessary on the GL path. This recheck uses exact game `e1fcfc58fad64697b542b60253f13f04b0944da4` and pinned Godot NG build2 `26443087b`. It is a new renderer-specific startup/stability gate after that recovery, rather than a repeat of rejected geometry or shader-warmup candidates.

## Matched driving comparison

The game source is identical between modes. Sequential A/B/B/A uses Safe/Separate/Separate/Safe, X3D cores 0–7/16–23, X11 OpenGL Compatibility, Dummy audio, fixed 60 Hz simulation, 960×600, rainy Bakery driving, Performance preset, 100 m view, 75% 3D scale, 24 m sun shadows, no adaptive graphics or radio, and equipment warmup. Each process has fresh absolute XDG data/config/cache paths and explicit English locale. Warm runs seed only that mode's own shader caches from its first cold run, without preferences or saves.

| Run | Median ms | P95 ms | Frames above 16.667 ms |
| --- | ---: | ---: | ---: |
| cold-A1 | 17.669 | 23.112 | 484/600 |
| cold-B1 | 13.381 | 19.228 | 60/600 |
| cold-B2 | 12.720 | 16.529 | 28/600 |
| cold-A2 | 17.852 | 24.685 | 529/600 |
| warm-A1 | 17.390 | 19.710 | 458/600 |
| warm-B1 | 12.616 | 14.053 | 3/600 |
| warm-B2 | 12.592 | 14.195 | 5/600 |
| warm-A2 | 17.563 | 19.953 | 502/600 |

Warm paired median reductions are 4.775 and 4.971 ms (27–28%); paired P95 reductions are 5.657 and 5.758 ms. Cold paired median reductions are 4.288 and 5.132 ms. All eight runs pass 600/600 focus and the one-completed-draw-per-sample gate. Player checksum 3378601536, traffic start/finish 1522419590/4171852641 and trajectory 1327399636 agree. All recorded route positions, fixed quality states and decoded endpoint RGB pixels match.

Draw/primitive counters are not identical between thread modes and are sampled through different submission pipelines. Identical source and endpoint images do not establish whole-route pixel/geometry equality. Rain remains active with 1,200 particles. The existing X11 refresh-rate `monitors` diagnostic appears in both modes; it is recorded separately from script/rendering failures. No Windows/macOS FPS or general city-wide frame rate follows from this route.

## Startup and graphical checks

The accepted gate contains 22 successful fresh-profile processes: eight timed drives, six actual menu startups, stock warehouse loading in both modes, 132 vehicle selections plus special/NPC occupancy checks in each mode, 14 Lotten day/night/deck views in each mode, and actual final-launcher startup with its default and explicit Safe CLI fallback. No script failure, texture-leak or context-loss diagnostic occurred in those accepted runs. Separate still emits the engine's experimental-mode warning.

The mutation fixture waits for each completed draw, verifies positive draw counts and asserts 960×600 captures. Its six paired static vehicle images were reviewed; small non-identical pixels remain, including a background pushing actor, so this is not a pixel-equivalence claim. The 1280×720 Lotten images were also reviewed. They are independent graphical checks, with clock/radio/flag variation. An initial private fixture used an invalid draw-info enum and an earlier first capture was 64×64; neither is counted in this accepted gate.

Nine isolated launcher dispatch checks verify argument boundaries, explicit GL, Safe environment override and Safe fallback for alternate renderers/drivers/displays or headless. They inspect process arguments without starting Vulkan. The real final default menu start reports Separate; the real explicit `--render-thread safe` start omits that warning and reaches the menu. `bash -n` passes. These observations bound the tested GL path and do not prove universal stability.

![Identical decoded Bakery endpoint in all eight timed runs](../verification/gl-thread-bakery-20261222.png)

## Local launcher change

The project and installed-game defaults remain Safe. The local launcher defaults to Separate only on its explicit X11/OpenGL3 Compatibility path; other renderer/driver/display paths retain Safe unless a thread mode is explicitly requested. `HARBORTOWN_RENDER_THREAD=safe` and `--render-thread safe` remain available. The engine pin, Vulkan default and platform export defaults are unchanged. No release was created.

Evidence is retained in `/home/yeager/.cache/hb-gl-thread-e1fcfc58/`: `comparison.json`, the eight cold/warm marker files, per-process invocation/result JSON, full logs, CSVs and endpoint PNGs. Original working-tree edits were excluded from the archive and preserved.

The active checkout also reached both graphical startup markers with the new default and a fresh isolated profile. Its pre-existing source edits were preserved; the performance comparison remains scoped to the clean committed-game archive.
