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

## Mixer fixed-chassis batch trial

A local experimental batch selected only direct children of the imported chassis assembly with the opaque `Graphite trim` or `Brushed equipment metal` finishes. All child pivots, wheels, occupants, glazing, light materials, tipper equipment, drum and chute were excluded. It merged 147 sources into two surfaces per mixer. A held 1280 × 800 OpenGL view changed about 400 draw calls (16,968 → 16,567) but increased rendered primitives by roughly 49,000 (1,778,534 → 1,827,740). Only 240 pixels differed between before/after screenshots, across the scene rather than a visible missing mixer part. The batched image was inspected.

Four paired 60-frame blocks in original/batched/batched/original order gave median frame times of 32.999/32.481/33.058/32.809 ms; there is no stable median gain. The construction scenario passed with the experimental batch after moving its build until the chassis entered the scene tree. Because the additional primitives offset the draw-call saving, the experiment was removed from game source. No default or release asset changed. Screenshots and scripts are under `~/.cache/harbortown-tests/mixer-{visual,timing}-pair*`; logs are `/tmp/mixer-{visual,timing}-pair.log`. Further work should target a representation that retains imported LODs and lowers both draw calls and primitive count.
