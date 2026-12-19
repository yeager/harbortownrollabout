# Driving CPU attribution — 2026-12-19

Two native X11 runs on the new Linux development workstation sampled only the steady 120-frame bakery driving route, after warm-up. Both completed with zero unfocused frames, the same traffic trajectory checksum (3535524723), 5,731 median draw calls and 1,257,784 median primitives. The final in-game screenshot was inspected.

The full Linux template-debug activation candidate was relinked without linker stripping, reusing existing objects. Its .text SHA256 matches the stripped candidate: 9d6411c30efa9e7ccfad2ac9c88bc686af96b32963d97ee4daf0fe1c83e82625. The unstripped executable has 211,717 defined symbols. No engine pin or game default changed.

CPU sampling used Ubuntu gperftools 2.18.1, libprofiler only (no allocator replacement), 250 Hz, toggled with SIGUSR2 at measured route start/end. Offline analysis used the upstream gperftools 2.15 Perl pprof script. The profile includes all sampled threads. These percentages describe recorded stack samples, not frame-time savings; cumulative rows overlap.

| Stack/function | First run | Second run |
| --- | ---: | ---: |
| Recorded samples | 1,054 | 1,041 |
| update_dirty_instances, cumulative | 24.0% | 24.8% |
| PairInstances::pair, cumulative | 9.8% | 11.7% |
| DynamicBVH::update, self | 6.5% | 5.2% |
| render_scene, cumulative | 16.6% | 15.5% |
| GDScriptFunction::call, cumulative | 14.9% | 14.6% |

Viewport CPU medians were 7.52/7.50 ms; GPU medians 10.59/10.63 ms. Game-update wall medians were 4.41/4.42 ms. These scopes overlap and must not be added.

## Interpretation and limits

Scene instance updates, spatial-index changes and pairing are a repeatable optimization lead. Source inspection confirms PairInstances currently queries spatial indices and reconstructs pair records during updates. This does not establish that the algorithm is incorrect or that any proposed replacement is faster. A targeted correctness scenario and controlled uninstrumented comparison are required before changing the engine or game defaults.

Roughly 28–30% of samples were attributed to condition-wait/syscall stacks. Driver-private symbols are incomplete (pprof reports a broad Mesa exported symbol), so neither those percentages nor driver names should be treated as precise CPU cost attribution. Sampling can perturb timing. The candidate's build configuration differs from the pinned editor; this is an attribution exercise, not a code-only speed comparison. Native Windows RTX 4060 performance remains unverified.

Private raw profiles, scripts, executable, logs and CSVs remain on the development machine under its local cache and private migration review directory. No raw profile, binary or screenshot was added to Git. No release was created.

Method references: [gperftools CPU profiler](https://gperftools.github.io/gperftools/cpuprofile.html), [offline analyzer source](https://github.com/gperftools/gperftools/blob/gperftools-2.15/src/pprof).
