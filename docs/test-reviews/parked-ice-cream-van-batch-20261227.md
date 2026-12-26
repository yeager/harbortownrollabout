# Parked ice-cream van batch pilot — 2026-12-27

A scratch-only AMD Linux candidate on archived local `main` at `038beba7` used pinned Godot NG `26443087b` and fresh absolute XDG profiles. Root-draw attribution at three Station route positions found the parked ice-cream van at `(−86, −0.015, 44.5)` contributing 428 and 282 draws in two exact-restored views. Other large roots had prior batching trials; some diagnostic roots did not restore counters and were excluded. The exact root-screen logs remain in `/home/yeager/.cache/ht-pedestrian-attribution-20261227/ROOT_PASS_SCREEN.md`.

The existing native-LOD helper merged 251 opaque fixed meshes into ten surfaces while preserving 77,691 vertices, 188,124 base indices and the ten material resource identities. No animation players were present. Near/far switching, original visibility, collision bounds and separate driving-model selection passed a pinned headless check. One local batch construction took about 36 ms; this is a startup diagnostic.

Paired 90-frame dry day/night Station drives retained identical positions, non-timing route columns, 90/90 window focus and byte-identical endpoint images. The candidate saved up to 219 draws but affected only 31/90 frames in each drive; paired median draw saving was zero. Four fixed 55 m actual-city day/night views saved 241 draws each, restored counters exactly and produced byte-identical candidate/control images. The north view showed the van; the east view was partly occluded. Full private evidence is in `/home/yeager/.cache/ht-pedestrian-attribution-20261227/ICE_CREAM_BATCH_RESULT.md`.

The limited moving-route ceiling does not justify a quiet-host FPS trial or product startup complexity now. The patch remains scratch-only. Neither Linux nor Windows FPS improvement is claimed.
