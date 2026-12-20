# Fire-station static mesh batch, AMD, 20 December 2026

All product game/engine files stayed untouched. The test project is an explicit `git archive` of game main `124050eb`, imported and run with pinned Godot NG `a1e61e917`. An earlier cache project was checked against this archive: `station_frame_times.gd` SHA-256 matched and `brandstation.glb` was byte-identical; its isolated imported-root draw diagnostic is therefore attributable to committed geometry. At bakery route frame 30 (x = -32.05), toggling imported `brandstation.glb` off/on changed 824 draw calls and 85,510 primitives. The same probe found bakery 460, clinic 283, police 202, library 192, and space museum zero draws. Runtime fire-station details are outside this imported-root category.

Cache-only `scripts/static_firehouse_batch_probe.gd` selects visible, opaque, static imported fire-station ArrayMesh children. It uses the committed `parked_vehicle_batch.gd` helper to merge 82 eligible source meshes into five material surfaces; hidden old garage/sign meshes, glazing and runtime pieces remain separate. The corresponding cache-only edit to `tools/station_frame_times.gd` adds `--firehouse-batch` and a frozen `--static-capture` camera mode. These files are retained privately under `~/.cache/harbortown-static-root-1220/main124/project/`; they are not product changes.

Four dry-night X11 bakery drives used fresh profiles seeded only with the same shader cache, fixed 60 Hz simulation, 960 × 600, 100 m view, Performance preset, pinned Compatibility renderer and X3D cores 0–15. All runs had 120 focused frames, equal per-frame positions and traffic trajectory checksum 1298381367. Order was control / batch / batch / control.

| Run | Median frame | P95 | Median draws | Median primitives |
| --- | ---: | ---: | ---: | ---: |
| Control 1 | 28.42 ms | 30.77 ms | 9,487 | 1,292,593 |
| Batch 1 | 27.98 ms | 29.98 ms | 9,388 | 1,297,142 |
| Batch 2 | 27.88 ms | 29.98 ms | 9,388 | 1,297,142 |
| Control 2 | 28.01 ms | 30.05 ms | 9,487 | 1,292,593 |

Pairwise per-frame median savings were 0.489 ms (82/120 faster) and 0.0085 ms (61 faster, 58 slower). The candidate saves 99 median draws but increases primitives by 4,549. The second pair offers no reliable steady gain.

Six frozen day/night front/side/rear A/B still pairs completed with exit 0. The fire-station building crop differed in 45, 76 and zero pixels in daylight front/side/rear, and 673, 26 and zero pixels at night. Full frames varied more because traffic, trees and a radio popup appeared at different phases. The night-front candidate popup intersects the rectangular building crop; observed building shapes, hidden garage replacements, sign, glazing and shadow silhouette looked intact, but pixel parity is not fully proven. The large full-frame differences also prevent using endpoint image hashes as fidelity proof. Each pair's images remain in `stills/` for review.

**Decision:** reject the default batch. The second timing pair has essentially zero median benefit, extra primitives, and incomplete image parity. No FPS or Windows claim. Evidence: `a1,b1,b2,a2/frames.csv`, `run.log`, `end.png`, `stills/`, `import-detail.log` and the cache-only patch files in this directory.
