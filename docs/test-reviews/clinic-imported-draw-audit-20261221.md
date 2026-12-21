# Imported-building draw attribution across the dry-night route

Game runtime source: isolated `/home/yeager/.cache/frame409-e6-trace/combined-current`, with `scripts/main.gd` byte-identical to game main `51a54811` and the committed lifebuoy and boule warmup product script. Engine: pinned Godot NG build 2, `26443087bfe952f18f84f3a1973f9c3bd2ad66eb`, installed as `godot-4.8`. The committed benchmark tool hardcodes the 25% frame; a local-only five-line `--draw-frame=` selector was added in the isolated archive. No active repository file was edited. Source comparison and logs are under this directory.

Each route run used fresh absolute XDG data/config/cache paths, X11/OpenGL Compatibility, separate render thread, fixed 60 Hz simulation, 180-frame dry-night Bakery drive, Performance preset, 100 m view, 24 m sun shadow, radio off, and equipment warmup. At the selected frame, the benchmark froze the route and hid/restored each imported GLB layer with settling draws. All three accepted runs exited zero, had no script errors, and restored all 68 imported resource groups exactly. The deltas are net frame draw calls in a held view, not timing or FPS gains.

| GLB | frame 45, x=-29.98 | frame 90, x=-23.73 | frame 175, x=-11.92 |
| --- | ---: | ---: | ---: |
| `brandstation.glb` | 561 | 550 | 209 |
| `polisstation.glb` | 410 | 183 | 0 |
| `bageri.glb` | 338 | 405 | 215 |
| `vardcentral.glb` | 298 | 315 | 327 |
| `bibliotek.glb` | 191 | 193 | 204 |

`vardcentral.glb` is the most persistent of these high-cost buildings across the sampled positions. Its GLB JSON has 288 mesh primitives and 13 materials; 108 primitives use `Clinic dark anodised frame`, 45 use `Reflective blue window glass`. Material-preserving spatial consolidation of clinic frames and window panes is a focused candidate for isolated visual and paired timing trials. No product change or steady-FPS improvement is established. Earlier facade-trim grouping was a different procedural-city helper and does not establish a result for this imported GLB.

Rejected measurements: early intended frame-90/135/175 sweeps actually repeated frame 45 because the old isolated benchmark ignored `--draw-frame`. Another attempt to copy the active uncommitted benchmark failed parsing due to its untracked `facade_batch.gd` dependency. These logs are retained only to document the correction; the accepted distinct-position runs are `f90/run.log`, `route90/run.log`, and `route175/run.log`.

## Rejected clinic consolidation prototypes

Independent visual reference: [Bergsjön vårdcentral, Boverket](https://www.boverket.se/sv/samhallsplanering/arkitektur-och-gestaltad-livsmiljo/arbetssatt/vardens-miljoer/larande-exempel2/bergsjon-vardcentral/) and [Lindesberg Hälsocenter glazing, Sapa](https://news.cision.com/sapa/r/lindesberg-halsocenter-maximize-natural-light-with-an-indoor-park-framed-with-glass-facades-and-glas%2Cc3285445). These support preserving the existing dark window frames and glazed facade; no appearance change was intended. Bob is installed but its scene DSL is not the owning source for this Blender-generated GLB. Astra 6.3 was not used.

A Blender 5.3.1 prototype reexported the GLB with selected window frames and panes joined by material and quadrant. A broad first variant accidentally merged the runtime-named entrance mat and failed startup; it was rejected. A narrower variant preserved those names, imported and ran, but changed the scene image. Regenerating the unmerged clinic from exact `tools/build_environment.py` also changed 32,178 pixels versus the committed GLB, despite matching node/material counts and draw statistics. This source/export drift prevents using regenerated GLB as a visually identical optimization baseline.

A second prototype grouped the original imported window meshes at runtime via `SurfaceTool.append_from`, preserving the committed GLB and named nodes. Using the same isolated game import for both sides, the 180-frame route completed without errors. Frames+glass grouping reduced median draws 6,683→6,587 but changed 1,446 endpoint pixels in the clinic window region (x70–334, y64–199). Opaque frame-only grouping reduced draws to 6,623 but still changed 958 pixels, maximum channel difference 42. The altered shading fails the exact-image parity gate. A later warm-cache A/B/B/A is documented below; no product change or FPS gain is claimed. Prototypes and logs remain under `candidate/` and `runtime-*`; active game/engine repositories were untouched.

A third runtime grouping kept opaque frames in 2 m spatial cells. It reduced median draws to 6,653 but still changed 714 pixels (maximum channel delta 42) in the clinic window area. [Control/candidate/difference crop](../verification/clinic-window-batch-rejected-20261221.png) shows small changes concentrated around window edges and shading; no missing silhouette is apparent at this camera, but exact parity fails. The change is consistent with grouped geometry receiving different per-instance lighting or shadow selection and/or transformed normal handling; the current evidence does not distinguish these causes. This route overlapped another agent's unrelated timed shader repeat, so its frame times are invalid as performance evidence. No further route runs were conducted in that initial visual audit after the overlap was discovered.

The runtime candidate's setup cost is reported in the later timing trial below. Its changed primitive count also indicates the grouping is not a pure draw-call replacement in Godot's counters. A visually unchanged implementation would need per-instance lighting/shadow and geometry attribution before paired timing. The current candidate remains rejected.

Further source inspection found that all 70 selected dark-frame nodes have unit scale and no rotation, making a scale-induced normal error unlikely. Grouped-instance light or shadow selection is a stronger hypothesis, but it remains unproved without renderer light-list attribution. The clinic candidate stays rejected.

## Warm-cache paired timing of the rejected runtime grouping

The original committed clinic GLB was retained and the 96-draw frame+glass runtime grouping was measured as a tradeoff on game main `669d4cf4` (main script differs only by an opt-in two-line clinic hook) with pinned Godot NG build 2. A 180-frame dry-night Bakery route seeded shader caches. The four A/B/B/A profiles cloned that seed's XDG data/config/cache, then removed saved `preferences.cfg` before launch so the benchmark's isolated-profile guard passed. All four runs used fresh absolute XDG paths, the same source/import and 180 focused frames. No script errors. Per-frame positions matched exactly, and endpoint PNGs were byte-identical within A controls and within B candidates. Candidate versus control changed 1,446 clinic-window pixels, maximum channel delta 69, bbox x70–334/y64–199.

| Run | Variant | Median frame | Median game update | Median draws | Median primitives |
| --- | --- | ---: | ---: | ---: | ---: |
| A1 | control | 18.581 ms | 4.861 ms | 6,683 | 1,098,373 |
| B1 | grouped | 19.139 ms | 5.111 ms | 6,587 | 1,115,437 |
| B2 | grouped | 20.723 ms | 5.537 ms | 6,587 | 1,115,437 |
| A2 | control | 20.370 ms | 5.394 ms | 6,683 | 1,098,373 |

Framewise paired control-minus-candidate medians were **−0.5745 ms** and **−0.3510 ms**. The candidate was slower in both adjacent comparisons despite saving 96 median draws, and it increased primitives by 17,064. The runtime grouping helper itself took 44.352/44.853 ms during city setup. Total city setup times varied independently (controls 11,559/12,766 ms; candidates 11,666/12,046 ms), so they do not prove a wall-clock setup delta. This benchmark records game-update CPU but not separate viewport CPU/GPU timing; those values cannot be reported from this CSV. The candidate is rejected on both visual and frame-time evidence. No product files were edited or pushed.
