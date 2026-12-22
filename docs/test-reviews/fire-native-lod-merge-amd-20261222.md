# Native-LOD-preserving fire-engine merge — AMD Linux, 2026-12-22

## Method

This diagnostic reused the isolated `fire-spatial/control` and `fire-spatial/candidate` projects from the earlier spatial grouping study. Runtime `scripts/main.gd` SHA-256 `153bda797ef8e410f29e329271c2c1ebf01d26905c3340952964089fdda8f123` matches game revision `7c665462`. It is not a current-main performance result. Only the candidate benchmark fixture was changed; active repositories were untouched.

Pinned Godot NG build 2 (`26443087b`) ran both graphical 30-frame traffic-follow scenarios on X11/OpenGL Compatibility at 960×600, dry night, Performance settings. Both logs report Separate rendering and 0/30 unfocused frames. Each process used its own fresh absolute XDG directories. The command shape was:

```sh
XDG_DATA_HOME=/tmp/ht-native-lod/data \
XDG_CONFIG_HOME=/tmp/ht-native-lod/config \
XDG_CACHE_HOME=/tmp/ht-native-lod/cache \
timeout 90s /home/yeager/.local/bin/godot-4.8 \
  --path /home/yeager/.cache/fire-spatial/candidate \
  --rendering-method gl_compatibility --resolution 960x600 \
  --script res://tools/station_frame_times.gd -- \
  --drive --dry-night --performance-settings --fire-follow \
  --batch-traffic --frames=30 --image=/tmp/fire-native-lod.png
```

Control used `fire-spatial/control`, `/tmp/ht-native-lod-control/{data,config,cache}`, omitted `--batch-traffic`, and captured `/tmp/fire-native-lod-control.png`.

## Candidate

The existing material merge uses `SurfaceTool.append_from`, which does not preserve imported LOD index dictionaries. A pinned headless inventory counted 710 fire-engine surfaces, 609 with LOD data and 2,389 total levels. The new isolated helper grouped only identical material, native threshold vector and conformal transform scale. It appended the original LOD indices with vertex offsets and retained their thresholds through `ArrayMesh.add_surface_from_arrays`. It rejected nonconformal or mirrored transforms; existing moving wheel/occupant and transparency exclusions remained. Unsupported parts stayed visible.

A standalone array diagnostic validated index ranges and round-trip LOD counts. Serialized source indices use 16-bit values for these small surfaces; the corrected diagnostic decodes them accordingly. The compatible-source inventory yielded 457 surfaces in repeated groups and 304 theoretical surface savings. SurfaceTool directly transforms normals with the basis, so conformal eligibility avoids the nonuniform normal-transform issue; this does not establish full graphical parity.

## Renderer result and decision

| Variant | Median draws | Median primitives |
| --- | ---: | ---: |
| Control | 10,810 | 875,725 |
| Native LOD merge | 10,506 | 875,867 |

Both exited zero. Player checksum `3814407417`, fire actor checksum `1497497261`, and traffic trajectory checksum `2032451610` matched. The merge saved 304 draws and added 142 primitives. Compared with the earlier merge's much larger primitive inflation, native LOD preservation repairs most of the excess geometry in this view. The remaining primitive difference has not been attributed.

The complete endpoint pair differs in 9,216 pixels. Some differences are in the randomized radio HUD; restricting comparison to rows below y=200 still leaves 5,763 changed world pixels, bounding box x363–652/y225–398, maximum channel difference 202. The inspected amplified difference image shows truck-region shading and lamp differences. Lighting selection, group-level LOD/culling and other causes remain unseparated.

Reject before warm A/B/B/A timing because graphical parity failed. No product change, verified FPS benefit or Windows performance result follows.

Local evidence: `/tmp/ht-lod-inventory.gd`, `/tmp/ht-lod-groups.gd`, `/tmp/ht-lod-merge.gd`, `/tmp/fire-native-lod.log`, `/tmp/fire-native-lod-control.log`, `/tmp/fire-native-lod.png`, `/tmp/fire-native-lod-control.png`, `/tmp/fire-native-lod-diff.png`. Candidate fixture: `/home/yeager/.cache/fire-spatial/candidate/tools/station_frame_times.gd`.

## Base-LOD isolation follow-up

Diagnostic on the same isolated `7c665462` game and pinned Godot NG build2 described in `/tmp/fire-native-lod-review-20261222.md`. Restored the pre-shadow/material-modification fixtures, then assigned `lod_bias = 1000000.0` to all fire-model MeshInstance3D descendants in both control and candidate during the follow-camera loop. This forces the highest-detail geometry. Source material and shadow settings were retained. No active repository files changed.

Both 30-frame graphical runs used explicit `--render-thread safe`, X11/OpenGL Compatibility, 960×600, dry night, Performance settings, `--fire-follow --no-radio`. Candidate additionally used `--batch-traffic`. Fresh profiles: `/tmp/ht-lod-base-{control,candidate}/{data,config,cache}`. Images/logs: `/tmp/fire-lod-base-{control,candidate}.{png,log}`; amplified difference: `/tmp/fire-lod-base-diff.png`.

Both exited0 without logged errors and had 0/30 unfocused frames. Player, fire and traffic trajectory checksums matched the earlier diagnostic. Control median draws10,782; candidate10,478. Both had exactly1,668,005 median primitives. Despite identical primitive totals, the images differ in6,497 pixels, bounding box x363–652/y228–398, max channel delta203.

This excludes differing ordinary LOD selection as a complete explanation of the visual mismatch. Equal primitive totals do not prove equal vertex data, normals, UVs, per-instance material coordinates, lighting or culling. The candidate remains rejected for graphical parity; no timing or FPS claim follows.
