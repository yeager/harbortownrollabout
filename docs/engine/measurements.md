# Engine measurements in Harbortown Rollabout

Timings and image comparisons of Godot NG changes with this game as the workload. The engine changes themselves, their probes and their rules are described in the [engine notes](https://github.com/yeager/godot-ng/tree/main/misc/harbortown). Moved here from the engine repository on 2027-01-02 so that it holds engine material only.

## Uniform reuse

Harbortown Rollabout at `71ac70ea` was compared in one process with the change switched on and off by a bench-only build. Eight views at 960 × 760, two of them at night, had zero differing pixels and equal draw and primitive counts.

### CPU measurement

Same views and bench build, two-core cloud machine, paused simulation, blocks ordered ABBA BAAB and then reversed in a new process, 240 frames per variant per run. GL draw entry points were replaced with empty functions, so driver draw cost and GPU time are excluded. Median frame ms, before → after:

| View | Draws | First order | Reversed order |
| --- | ---: | --- | --- |
| Spawn street | 19,159 | 43.9 → 41.7 (−5.0%) | 34.8 → 32.9 (−5.4%) |
| Spawn street, reverse | 18,209 | 26.5 → 21.7 (−18.1%) | 28.3 → 27.8 (−2.0%) |
| West avenue | 13,750 | 17.6 → 16.5 (−5.9%) | 17.7 → 15.7 (−11.6%) |
| Tram station | 22,323 | 43.2 → 36.7 (−14.9%) | 48.8 → 46.5 (−4.8%) |
| Bakery cross | 9,771 | 15.4 → 15.1 (−2.4%) | 16.1 → 16.0 (−1.1%) |
| Practice yard | 18,662 | 35.1 → 33.6 (−4.3%) | 30.3 → 27.4 (−9.8%) |
| Night spawn street | 18,929 | 40.8 → 37.8 (−7.5%) | 42.0 → 43.3 (+3.1%) |
| Night west avenue | 13,415 | 27.0 → 21.8 (−19.2%) | 20.9 → 19.3 (−7.7%) |

Fifteen of sixteen medians fell, with a median change of −5.7%. The host was noisy and blocks overlapped in most runs, so treat individual percentages as rough.

No GPU, Windows, macOS, mobile, web, multiview or lightmap run has been made. This is not an FPS result.

### Radeon comparison

The game's [pickup route](https://github.com/yeager/harbortownrollabout/blob/main/docs/test-reviews/fitted-road-20270102.md#pickup-route) compared `84f437b4` with the pinned engine on an integrated Radeon under Weston. Images matched. Three road sections were faster and three slower, so the software result above has not been shown to help on a GPU.

## Light counts

Engine change: [light counts](https://github.com/yeager/godot-ng/blob/main/misc/harbortown/UNIFORM_REUSE.md#light-counts).

Render-thread CPU, method as above, game `f4c2a93` in its default evening light with distant stand-ins active, two runs per engine in ABBA order, 90 frames per view and run:

| View | Draws | Median frame |
| --- | ---: | --- |
| Spawn street | 11,300 | 28.0 → 25.2 ms (−10.1%) |
| West avenue | 9,619 | 22.2 → 20.8 ms (−6.2%) |
| Tram station | 11,900 | 27.8 → 25.5 ms (−8.0%) |
| Practice yard | 8,946 | 24.8 → 23.4 ms (−5.7%) |

Single runs varied by up to 10% that afternoon, so the comparison was repeated with four runs per engine. The means changed by −7.2%, −6.1%, −9.3% and −8.6% in the same order.

Mesa llvmpipe with empty draw calls on two cores. No GPU run has been made, and the earlier uniform reuse showed no clear gain on the Radeon.

## Recorded index buffers

Four Harbortown city views (two streets, the practice yard and one street at night) at 960 × 760 had zero differing pixels with the change switched on and off in one process.

### CPU measurement

Method as for [uniform reuse](#uniform-reuse), against `70aa3b7b8`, game `71ac70ea`. GL draw calls were empty, so driver draw cost and GPU time are excluded. Median frame ms, before → after:

| View | Draws | First order | Reversed order |
| --- | ---: | --- | --- |
| Spawn street | 19,146 | 49.2 → 45.9 (−6.8%) | 50.8 → 46.9 (−7.6%) |
| Spawn street, reverse | 18,209 | 38.3 → 34.9 (−8.9%) | 39.6 → 38.6 (−2.5%) |
| West avenue | 13,750 | 32.8 → 29.6 (−9.7%) | 32.6 → 30.6 (−6.3%) |
| Tram station | 22,313 | 52.4 → 50.9 (−2.9%) | 59.6 → 56.6 (−4.9%) |
| Bakery cross | 9,771 | 31.7 → 29.5 (−6.9%) | 31.6 → 29.8 (−5.8%) |
| Practice yard | 18,662 | 48.5 → 47.4 (−2.4%) | 50.6 → 49.1 (−3.0%) |
| Night spawn street | 18,929 | 57.1 → 52.6 (−8.0%) | 53.0 → 50.0 (−5.7%) |
| Night west avenue | 13,415 | 39.9 → 37.2 (−6.8%) | 34.9 → 34.0 (−2.6%) |

All sixteen medians fell, with a median change of −6.0%. An earlier reversed night west avenue run overlapped with compiler jobs, showed +7.7% and was replaced; a second repeat measured −7.2%. Blocks overlapped in about half the runs on this two-core host, so individual percentages are rough.

No GPU, Windows, macOS, mobile, web or multiview run has been made. This is not an FPS result.

### Radeon comparison

The game's [pickup route](https://github.com/yeager/harbortownrollabout/blob/main/docs/test-reviews/fitted-road-20270102.md#pickup-route) compared `84f437b4` with the pinned engine on an integrated Radeon under Weston. Images matched. Three road sections were faster and three slower, so the software result above has not been shown to help on a GPU.

## Receiver floor

Harbortown Rollabout used −2 m with its lowest visible surface at −1.61 m. Of 24 random camera positions under four lightings, 23 matched byte for byte. The last one differed by 61 bytes, and two runs without the floor differed by 75 in the same view.

Game `0d13439b` in its default evening light, Compatibility renderer, 960 × 760, two cores, GL draw calls empty. Stand-ins for distant parked vehicles were active. Medians of 120 frames per setting, in both orders:

| View | Draws | Primitives | CPU, first order | CPU, reversed |
| --- | --- | --- | ---: | ---: |
| Spawn street | 15,625 → 12,506 | 3.54 → 2.75 million | −7.4% | −4.6% |
| West avenue | 13,923 → 9,784 | 1.82 → 1.34 million | −8.4% | −6.9% |
| Tram station | 14,196 → 12,527 | 2.88 → 2.35 million | −4.9% | +1.4% |
| Practice yard | 9,031 → 9,031 | unchanged | +0.1% | +2.4% |

The last view had nothing to leave out and shows the noise level. All runs used Mesa llvmpipe. GPU time, Windows, the RenderingDevice renderers and multiview have not been measured, although the culling code is shared.

## Group wait

Render-thread CPU medians in four game views without a render thread changed by −5.3%, −1.8%, +1.2% and −1.4%, which is within the noise of two runs per engine. No timing was made with a render thread, and nothing was run on a GPU or on Windows.

## Volume query cache

A and B were local Linux editor builds from Godot NG `26443087b`, with only B
using the cache. Both used the same archived game `802f98f4`, Ryzen 9 9950X3D
96 MiB L3 cluster (CPUs 0–7 and 16–23), integrated AMD graphics, Mesa 26.2.4,
X11 OpenGL Compatibility under Weston, 960 × 600, separate render thread,
VSync off and fresh XDG profiles. Each row represents four runs. Positive
paired differences mean less wall time with the cache.

| Drive | Frames per run | A1 / B1 / B2 / A2 median ms | Paired median savings ms |
| --- | ---: | --- | --- |
| Bakery, evening rain | 120 | 12.35 / 11.92 / 12.01 / 12.34 | 0.30 / 0.41 |
| Bakery, evening rain | 600 | 12.81 / 12.40 / 12.41 / 13.33 | 0.33 / 0.80 |
| Station, dry midnight | 180 | 10.33 / 10.06 / 9.72 / 10.11 | 0.23 / 0.49 |

All 3,600 frames retained focus. Positions, traffic checksums, draw calls,
primitives and endpoint images matched within each series. The 10-second
kernel CPU pressure average was zero in both short series. Background work
raised it to 0.49% during the last long control. Treat that pair cautiously.
A separate unrestricted-affinity series overlapped other builds and was
discarded. The local evidence supports a typical saving of a few tenths of a
millisecond. Both variants still had frames longer than 62 ms. No package,
other platform or general performance claim follows.

With the matching editor on PATH as `godot`, run from the imported game
checkout. Use fresh absolute XDG data, config and cache paths per process.
Set OUT to a separate absolute output directory for each run.

```sh
taskset -c 0-7,16-23 godot --display-driver x11 --rendering-method gl_compatibility \
  --rendering-driver opengl3 --fixed-fps 60 --script res://tools/station_frame_times.gd -- \
  --bakery --drive --frames=120 --performance-settings --view-100 --scale-3d-75 \
  --short-sun-shadows --no-adaptive-graphics --warm-equipment --no-radio --require-focus \
  --csv="$OUT/frames.csv" --image="$OUT/end.png"
```

For long Bakery use 600 frames. For Station replace `--bakery` with
`--dry-night` and use `--frames=180 --view-130` in place of the corresponding
Bakery options.
