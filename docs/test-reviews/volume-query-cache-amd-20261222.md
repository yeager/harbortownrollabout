# Spatially coherent volume queries on Bakery, AMD Linux

Game main 802f98f4ff11b3e4f8f4e3c3a3af35eebf117125 and yeager/godot-ng 26443087bfe952f18f84f3a1973f9c3bd2ad66eb were archived separately. The game archive was imported with the pinned Godot NG build 2 executable. Both measured editors were rebuilt locally from the pinned source with the same SCons arguments and cached Linux editor objects. SCons regenerated the archive version stamp. These local editor binaries report 4.8.stable.custom_build and omit NGX. The pinned editor, templates, game and engine worktrees are unchanged. The earlier 22.80 ms control on game b8a0778f does not enter the comparison.

## Hypothesis

Build 2 CPU samples in the game repository's docs/test-reviews/build2-cpu-sampling-20261221.md rank scene pairing among the highest active engine costs. The independent build2-pair-substage-20261221.md attributed about half the instrumented pair time to spatial queries. Nearby moving vehicle parts often intersect the same set of lights. The cache-only candidate volume-cache.patch allows geometry to query the volumes index once for a region expanded by two world units on each side. Each subsequent fully contained box tests the cached leaves with the original inclusive comparison before the normal exact geometry, type mask and pair allocation checks. The leaf bounds come from the actual index, including motion quantization. Each scenario holds at most 32 entries in traversal order. Overflow or enclosure failure falls back to the original query. Insert, update, removal and incremental reordering of the volumes index invalidate the list. Queries in the opposite direction and existing pair-list handling are unchanged.

## Procedure

- The isolated cache is /home/yeager/.cache/hb-astra-perf-802f98f4. build.sh, candidate.py and volume-cache.patch record the executable build and source difference. The patch passes git apply --check against the engine checkout.
- Each launch used separate, fresh, absolute XDG data, cache and config directories. Headless Weston 16 GL kiosk with Xwayland ran at 960 × 600. The game used AMD radeonsi Mesa 26.2.4 in OpenGL Compatibility, separate render thread, VSync off, fixed 60 Hz simulation, evening rain, 100 m view, 0.75 scale, 24 m sun shadows, no adaptive graphics, no radio and equipment warmup. bench.sh records the exact flags. All editors reported the same X11 input method warning and ALSA device initialization failure, followed by dummy audio.
- Discarded timing series A1, B1, B2, A2 retained all 480 focused frames, exact per-frame positions and geometry counts and identical endpoint PNGs. Concurrent unrelated CPU compilation and Blender work overlapped B1. CPU pressure rose from 0 to 2.40 percent in its final 10-second average. Timing in discarded-summary.json is excluded.
- Graphical probe.sh ran the 80-phase pairing_lifetime_probe.gd from the local migration evidence on both editors. Removal, hide/show, overlaps and replacement checks all passed. All image files and samples.json were byte-identical across editors, including SHA-256 7249d037aa8daaf220489cdf2b50e2ceba1fd2758fd1a95574e77b84fe1226bb for the JSON. This is a correctness probe only.
- A third, instrumented binary V added the oracle in validate.patch to B. It executes the baseline BVH query as well and aborts on a missing, extra or reordered result. The counters at 200,000 and 1,300,000 queries both fall inside the V1 logged route interval. Their difference spans 1,100,000 queries, including 1,029,443 cache hits (93.59%) and 250 dense/precision fallbacks to the original path. The other 1,099,750 cached or freshly populated queries produced 3,722,946 matching leaf IDs in the exact reference order. No assertion fired. V1 had the same route checksums, focus and PNG as A1. Startup was quite different, with 71,514 fallbacks before 150,000 queries. High-density scenes can pay twice for traversal. V1 timings are excluded.

## Monitored engine comparison

The rerun used taskset -c 0-7,16-23 bash rerun.sh A3 B3 B4 A4, the workstation's 96 MiB L3 cluster, for both editors and Weston. Monitoring sampled the kernel CPU pressure and top CPU users every two seconds. All 16 in-route snapshots reported 0.00% CPU pressure over the preceding 10 seconds. Other CPU-bound tests and compilation were active, primarily on the other cluster. One ninja sample was on the same cluster in A3. This was not an idle machine. A3-summary.json, load-A3.json and load-A3.log retain the evidence.

| Run | Median ms | P95 ms | Max ms | Over 16.67 ms | FPS over sample | Game update median ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| A3 | 12.352 | 13.852 | 16.447 | 0/120 | 79.67 | 3.111 |
| B3 | 11.921 | 13.901 | 17.475 | 1/120 | 82.06 | 3.102 |
| B4 | 12.010 | 13.551 | 15.829 | 0/120 | 81.84 | 3.126 |
| A4 | 12.341 | 13.652 | 16.828 | 1/120 | 79.83 | 3.103 |

A3 minus B3 was 0.430 ms comparing run medians and 0.298 ms taking the median of matched frame differences. B3 was faster on 85/120 frames.
A4 minus B4 was 0.331 ms comparing run medians and 0.406 ms taking the median of matched frame differences. B4 was faster on 93/120 frames.

All four processes exited successfully with 120/120 focused frames each. Player checksum 2959828472, traffic trajectory 3535524723 and every non-timing column matched, including draw calls and primitives on all frames. Median draws were 9,549.5 and median primitives 1,326,334. End PNGs matched byte for byte. The inspected view shows the ambulance, adjacent pedestrians, fire station, rain, HUD, road lights and traffic intact. FPS over sample is 1,000 divided by the arithmetic mean interval in ms. P95 uses nearest rank.

This is a small local median improvement in both orders. The 95th percentile changed in opposite directions and one frame exceeded 16.67 ms in each variant. These findings do not establish an improved worst case or justify an engine pin change by themselves.

## Independent 600-frame engine comparison

The second series used FRAMES=600 taskset -c 0-7,16-23 bash rerun.sh A5 B5 B6 A6. It used the same local A and B editors and settings, new profiles and a longer route extending through the junction to the bridge. See A5-summary.json, load-A5.json, A5-windows.json, reproduce.md and the per-run logs, CSVs and images.

| Run | Median ms | P95 ms | Max ms | Over 16.67 ms | FPS over sample | Game update median ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| A5 | 12.806 | 16.455 | 62.730 | 28/600 | 73.47 | 3.134 |
| B5 | 12.402 | 15.614 | 62.464 | 22/600 | 75.78 | 3.080 |
| B6 | 12.409 | 16.250 | 63.690 | 25/600 | 75.13 | 3.112 |
| A6 | 13.330 | 17.663 | 65.239 | 43/600 | 70.11 | 3.232 |

A5 minus B5 was 0.404 ms comparing run medians and 0.334 ms taking the median of matched frame differences. B5 was faster on 442/600 frames.
A6 minus B6 was 0.921 ms comparing run medians and 0.801 ms taking the median of matched frame differences. B6 was faster on 508/600 frames.

All four 600-frame runs succeeded with full focus (2,400/2,400). Player checksum 3378601536, traffic trajectory 1327399636, every frame's position, draw calls, primitives and effective quality matched. Medians were 9,975.5 draws and 2,066,485 primitives. The endpoint images are identical. The inspected frame shows the ambulance approaching the bridge, the preceding vehicle, canal, trees, HUD and rain. These are endpoint comparisons. No full-route image identity is claimed.

The two-second monitor observed 0.00% CPU pressure (10-second average) in the A5, B5 and B6 route intervals. An unrelated Xvfb process appeared briefly during A5 warmup before its recorded samples. Other CPU-bound tests and compilers were active mostly on the other cluster. Pressure rose during A6 setup, then decayed from 0.49% in its first route snapshot to 0.12% at exit. A6 also had the highest game-update median. The 0.524 ms drift between long-run control medians limits attribution of the larger A6/B6 gain. The two shorter paired comparisons and A5/B5 support approximately 0.3–0.4 ms better typical frame time on this workstation with X3D affinity and Separate. Both long candidates remained near 12.4 ms median. There were 5, 6, 5 and 7 frames above the 33.33 ms budget in A5/B5/B6/A6, respectively. Maxima exceeded 62 ms in all four, with recurring slow intervals near frames 182, 208, 216, 221 and 513. The candidate does not resolve those hitches.

Keep the patch for further engine testing. This is specific to locally compiled editors in this graphics configuration. No unconstrained-affinity, package, Windows, macOS or general engine speed claim is supported. Before adoption the implementation should avoid direct dependence on DynamicBVH node internals, review future index invalidation paths and test dense-volume workloads where fallback costs may dominate. No active engine source, binary or pin was changed by this experiment. The independent source-launcher comparison is in launcher-report.md and uses the installed pinned editor without this engine patch.

## Fork source publication

The locally built candidate and review were published directly to `yeager/godot-ng` `main` as `d7537b39fd`. The game remains pinned to build2 `26443087bfe952f18f84f3a1973f9c3bd2ad66eb`; its installed editor and export templates were not replaced. This source commit does not change current game performance. A future pin update requires matched editor/templates and platform checks.
