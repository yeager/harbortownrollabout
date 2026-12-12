# Full-length tram seat instancing — 2026-12-12

## Outcome

A source-only experiment is available with `-- --experimental-tram-seats`. Normal rendering remains the default. It instances the immutable upholstery, seat supports and loop mounts within each articulated body. It does not merge doors, boarding steps, drivers, passengers, bogies or deforming gangways. Original native meshes and seat locations remain, including 72 seats per train. The broad game goal and Windows RTX 4060 performance problem remain open; no release artifacts were replaced.

## Implementation and ownership

`scripts/tram_seat_instances.gd` accepts the explicitly named static parts below direct `Moquette seat` children. Groups require the same native mesh identity, part role and renderer settings. When materials are separate resources, their stored properties must match. A fresh group material is duplicated: the original private resources are retained independently. This is a restricted immutable-seat contract, not global deduplication of mutable game materials. Repainting or moving individual seats later would require rebuilding or disabling their instances.

Groups stay under each car. Their local transforms are accumulated from the original node hierarchy, without a world-space inverse round trip. Only rigid unit-scale instances are accepted. Skinning/morphs, transparent/emissive materials, overlays and custom visibility/bounds are excluded. Bounds include all accepted instances. The original source nodes use zero render layers, retaining their children and all gameplay/inspection references; hiding the chair node would incorrectly hide its independent grab loop. Preparation is idempotent. Local grouping still changes culling/light assignment granularity and is not a universal lighting guarantee.

Six bodies accepted 92 / 160 / 92 sources in each direction: **688 original render objects → 36 groups**. The build is called after ordinary full-length service setup, only behind the flag. Future package CI includes the structural scenario and the existing full-length startup audit in both flag states.

## Verification

- Fresh-data `tests/tram_seat_instances.gd` passed: differently colored private upholstery stays separate; source child visibility, original material ownership, bounds, car motion and idempotence are checked.
- Fresh-data `tests/tram_full_length_start.gd` passed without the flag and with it. The enabled run checks actual groups/counts, bounds, source layers/material independence and repeat preparation before the original audit. That audit covers both trains, seats/passengers, platform-facing stationary doors/steps, departure interlocks, passenger exchange, day/night lights and displays in seven languages.
- The source implementation completed **36 paired graphical views**: six bodies × daylight/night × two interior directions and a side-window view, at 960 × 600 in Compatibility on Radeon Renoir. All six cars' interior day/night boards were visually inspected. The largest changed image had 268 pixels; maximum channel difference across the set was 37. The largest-difference original/candidate crop was also inspected. Shape, fabric placement, supports and grabs remain in the reviewed views; small shading/edge differences remain, so universal pixel equivalence is not claimed. Existing occupant presentation is not assigned a new quality score.
- Before captures, the source fixture moved the actual articulated train to three route positions and verified every native instance transform against its original node's global transform with the renderer-backed instance buffer. It then restored the scheduled stop.
- An earlier cache prototype completed the same 36-view fixture and a copy of the complete startup audit. Its image maximum was 303 pixels / 37 channel values; the final source, with additional guards and the actual flag, was checked separately as above.
- Actionlint and changed-file whitespace checks passed. No localization catalogs changed.

## Held-city measurements

Cache prototype, original scene/private source materials versus seat instances, same-process ABBA/BAAB; 60 settling frames and 80 samples per block. Godot 4.8 RC 2 / Compatibility / Radeon Renoir, actual 960 × 600, daylight/dry, 3D scale 1, V-Sync and frame cap off. The main callback is stopped and time scale is zero. These are held city views, not driving or startup latency. Clean exit; 640/640 focused samples.

| View | Original → instanced median ms | Calls | Primitives |
| --- | ---: | ---: | ---: |
| Forecourt | 34.339 → 33.718 | 15828 → 15732 | 1313782 → 1326534 |
| Close pump, trams beyond | 47.528 → 45.955 | 24377 → 23355 | 2453048 → 2468428 |

Forecourt block medians were 34.259 / 34.305 / 33.354 / 34.424 ms; close-view medians were 45.320 / 47.832 / 47.398 / 46.278 ms. Both held city A/B images were pixel-identical. Grouped culling increases primitive totals slightly. The small local timing differences do not establish a stable portable speedup. The final source accepts the same 688/36 subset, but the timing run used the cache prototype; source validation above is functional/visual.

A one-second host trace captured 68 samples during the seat run: kernel I/O PSI `some avg10` ranged 5.04–47.95 and `full avg10` 3.84–42.22; memory `some avg10` ranged 0–0.18. This concurrent system-pressure evidence limits timing confidence. It is not aligned to individual frame rows, does not identify another process or establish that a specific frame stall was caused by I/O.

## Rejected general body batching

The existing native-LOD parked helper, with moving subtrees excluded, accepted only 13 sources → 3 surfaces per body (78 → 18 total). In two held city views it reduced calls by only 10 and 95; primitive counts rose slightly. Original/candidate median times were 45.160 → 43.944 and 62.385 → 64.321 ms. City image differences were 0 and 92 pixels (maximum channel 52). This method did not justify tram integration. The seat-specific implementation above preserves native instancing rather than rebuilding geometry.

## References and local evidence

Independent A35 visual references searched during this rendering review: [Spårvägssällskapet A35](https://www.sparvagssallskapet.se/vagnhallen/typ.php?typ_id=1035), [Lokman Tvärbanan photo archive](https://lokman.se/Tagbilder/Svenska_tag/SL_Spartrafik/TvB.htm), and [A35 interior photograph](https://commons.wikimedia.org/wiki/File:Tv%C3%A4rbanan_2013a.JPG). This change preserves existing modeled geometry and artwork; it does not copy reference photographs or claim new exact-model measurements.

Under `~/.cache/harbortown-tests/`:

- `tram-static-native-profile.gd`, `tram-static-native.log`, `tram-static-native-20261212/{paired.csv,summary.json,snapshot-*.png}` retain the limited general-body probe.
- `tram-seat-instances-candidate.gd`, `tram-seat-instancing-profile.gd`, `tram-seat-instancing.log`, `tram-seat-instancing-20261212/{paired.csv,summary.json,snapshot-*.png}` retain the seat timing prototype; `tram-seat-host-pressure-20261212.csv` is the concurrent host trace.
- `tram-seat-startup-audit.gd/.log` and `tram-seat-render.gd/.log`, `tram-seat-render-20261212/` retain prototype validation.
- `tram-seat-source-render.gd/.log`, `tram-seat-source-render-20261212/{pairs.csv,summary.json,car*-original.png,car*-instanced.png,review-car-*.png,largest-difference-comparison.png}` retain actual-source verification. The source fixture requires `--experimental-tram-seats` and an absolute output directory through the isolated launcher with graphics.
- `tram-seat-source-start-enabled.log` and `tram-seat-source-start-default.log` record final startup scenarios.

Long normal driving, loading/memory cost, adverse weather, wider night light conditions, other renderers and Windows/NVIDIA still need measurement before default activation.
