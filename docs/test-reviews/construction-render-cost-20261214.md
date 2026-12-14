# Construction-site render cost isolation — 2026-12-14

Godot NG 4.8 stable1, OpenGL Compatibility, local Radeon Renoir. A cache-only copy of `render-root-cost-isolation.gd` alternated the normal scene with either the complete construction-site root, its parked wheel loader, or its two concrete mixers hidden. The same two fuel-station views, 960 × 600 window, fixed daylight and traffic seed, 60 settling frames and 80 measured frames per block were used. Each of the three runs collected 640/640 focused frames and exited successfully. Hiding geometry is an attribution diagnostic, not a proposed game change. No game source or graphics default changed.

| Hidden root | Overview draw calls | Close pump normal → hidden draw calls | Close pump normal → hidden primitives | Close pump block medians, hidden / normal / normal / hidden (ms) |
| --- | ---: | ---: | ---: | --- |
| Whole construction site | 14,624, unchanged | 24,386 → 22,001 | 2,453,528 → 2,347,572 | 29.614 / 32.841 / 33.216 / 31.578 |
| Parked wheel loader | 14,624, unchanged | 24,386 → 24,126 | 2,453,528 → 2,443,910 | 33.370 / 35.602 / 35.894 / 34.439 |
| Two concrete mixers | 14,624, unchanged | 24,386 → 22,918 | 2,453,528 → 2,385,200 | 32.907 / 36.505 / 33.410 / 32.207 |

The mixers account for 1,468 of the site's 2,385 close-view draw calls; the wheel loader accounts for 260. These subtraction counts are exact for the held view, but the timing is noisy and the separate runs must not be added as if they were a normal-driving benchmark. The overview's identical draw calls and primitives show these roots were already culled there. The two mixers are a better next candidate than reducing detail across the entire city. Preserve their animated drum, chute, wheels, lights, occupants and material appearance when optimizing fixed geometry, and then compare paired views plus normal driving. Windows RTX 4060 performance remains unmeasured.

Raw CSVs, logs, images and diagnostic copies are under `~/.cache/harbortown-tests/goal-perf-20261214/construction-{held,loader,mixers}/` and `~/.cache/harbortown-tests/construction-{root,loader,mixers}-cost-isolation.gd`.

## Mixer geometry follow-up

Both live mixers contain 870 mesh nodes. Applying the existing safe `StaticMeshInstances.build` probe to each mixer grouped only 16 meshes into five groups, so this mechanism cannot materially address the 1,468 close-view draw calls. The imported tipper chassis accounts for 516 mesh nodes in the mixer hierarchy (543 when inspected including dynamically added cab details). Its most common mesh labels are wheel lug nuts (60), rim-hole shadow pockets (60), and step grips (16); its largest material families are Graphite trim (173), Brushed equipment metal (163), and Dark blue formed steel (66). The next candidate is a narrowly selected merge of immutable chassis detail by material. Wheels, occupants, lights, glazing, tipper bed, steering and animated mixer equipment need to remain separate. This is a target identification, not a measured frame-rate improvement. The probe scripts and output are in `~/.cache/harbortown-tests/mixer-{instance,hierarchy,chassis}-probe.gd` and `/tmp/mixer-{instance,hierarchy,chassis}-probe.log`.
