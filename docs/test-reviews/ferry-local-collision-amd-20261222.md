# Stable Lotten collision transforms — AMD Linux

Lotten's private collision space now composes each moving attachment's local Node3D transforms up to the boat. This avoids converting an unchanged gate or helm into world coordinates and back as the hull heaves and rolls. Broken inheritance, top-level attachments and unrelated nodes retain the previous world-relative fallback. Actual gate and helm movement still updates the collision bodies.

## Reproduction and negative control

The isolated control is exact game `7bdc7afd6b4f0b599598036704b3cbc6260e4b01`, using pinned Godot NG build 2 (`26443087b`) and fresh absolute XDG profiles. Each landing holds the trip clock while advancing 1,500 real wave poses at 60 Hz. The attached character stays in the same local position, and all three gate/helm attachments remain stationary relative to the boat.

| Held landing | Previous moving-pose changes | Previous collision queries | Revised changes / queries |
| --- | ---: | ---: | ---: |
| South | 225 | 1,230 | 0 / 0 |
| North | 354 | 2,320 | 0 / 0 |

Neither version relocated the character in these holds. A dedicated regression requires stationary attachments not to trigger collider changes or collision queries. It fails on the previous runtime and passes with the revised runtime at both ends. The separate idle-camera regression also passes 3,000 wave frames and its existing 480 bridge-ray checks.

The focused local-hierarchy test covers nonuniform nested scale, actual local rotation, top-level descendants and ancestors, a top-level owner, a non-Node3D separator and an unrelated node. These checks cover the transform ownership contract rather than assuming every future attachment inherits directly from the boat.

## Scope

This changes collision bookkeeping, not the model, walking capsule, clearance margins, ramps, floor sampling or avatar scale. The full-game hardware idle observer was rerun on AMD X11/OpenGL Safe at 1280×720. Both jetty and aboard views at both landings were reviewed with no visible regression. The observer freezes trip progress while real wave motion advances; these images are not frame-rate measurements.

The probe's mooring timings are instrumented headless samples, not a rendered A/B benchmark. No general FPS or Windows/macOS performance gain is claimed. Evidence remains under `/home/yeager/.cache/ht-ferry-local-geometry-7bdc/`; the previous-runtime probe is under `/home/yeager/.cache/ht-trionn-staged-linux-20261222/`. The initial candidate invocation lacked one generated GLB import descriptor and is excluded; the incremental editor import and subsequent runs succeeded.

Final functional gate passes the hierarchy and wave-stability regressions, actual gate collision, complete deck route and captain recovery, boarding, checkpoint reload, avatar changes, transfer at both landings, both passenger crossings and idle/bridge cameras. The final dedicated stability test repeats the expected old-runtime failure with 579 redundant body-pose changes and 3,550 queries, while the revised runtime reports zero at both ends. Test sources, runtime hashes and logs are retained with the review evidence.
