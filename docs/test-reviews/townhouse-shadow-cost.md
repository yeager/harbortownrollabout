# Parked vehicle shadows at the townhouses

On 2888e77d, disabling the sun's shadows temporarily dropped the first entrance view from 10,377 draws to 21 with occlusion active. In a separate diagnostic I disabled and restored casting one city child at a time for groups with at least 70 visible casters within 80 m. The 25 groups with positive reductions accounted for 9,784 draws and each restored the original count. The police station cost 1,429, the ladder truck 957 and the rally coupe 768. These counts include offscreen shadows.

The [previous isolation](parked-shadow-isolation-x3d-amd-20261219.md) removed nearby shadows on a preset already limiting distant shadows. Here the default sun range is 45 m. Select only normal shadow casters with nonzero layers under parked cars and displays whose origins are at least 56 m from the first camera. Hold that selection fixed for the full comparison. Leave sunlight, nearby shadows and colour geometry enabled.

## Reproduction

Run from the imported game root with the pinned NG 26443087b build on Linux. Use a fresh profile for every launch. The measured runs used Xvfb, a warm copy of the Mesa shader cache, eight llvmpipe workers and CPU affinity 0–7 and 16–23.

```bash
run=$(mktemp -d "$HOME/.cache/townhouse.XXXXXX")
export XDG_DATA_HOME="$run/data" XDG_CONFIG_HOME="$run/config" XDG_CACHE_HOME="$run/cache"
export LIBGL_ALWAYS_SOFTWARE=1 LP_NUM_THREADS=8
taskset -c 0-7,16-23 xvfb-run -a -s '-screen 0 960x760x24 -nolisten tcp' \
  godot-4.8 --audio-driver Dummy --rendering-method gl_compatibility \
  --resolution 900x720 --windowed --script res://tools/townhouse_shadow_cost.gd
```

The game resizes to 960 × 760. For each view use ABBA BAAB with three settling frames and eight timed frames per block. Mode 1 is A, original. Mode 0 is B, distant casting disabled. Exclude the final restoration block from timing. The tool compares every block's RGB data to the first original, checks draw stability per mode and saves the first pair under user://.

View | Original draws | Trial draws | Original ms | Trial ms | Repeat original ms | Repeat trial ms
--- | ---: | ---: | ---: | ---: | ---: | ---:
0 | 10377 | 4338 | 81.97 | 58.42 | 104.03 | 77.43
1 | 10724 | 4350 | 91.44 | 60.68 | 104.99 | 69.55
2 | 9332 | 5007 | 92.04 | 75.45 | 109.03 | 83.97
3 | 7564 | 4878 | 94.36 | 85.18 | 81.03 | 70.21

Both runs selected 21,513 parts. The initial prototype saved the last pair per view. All four pairs matched exactly and were visually reviewed. The checked-in repeat passed every comparison including restoration. Repeat counts were 24 higher in views 0–1 and 48 higher in views 2–3 for both modes. Within-view reductions reproduced exactly.

## Decision

Keep this diagnostic out of gameplay. A radial cutoff can remove visible shadows at the edges of a wide camera or under low sun. Test a camera-depth bound with allowance for vehicle extent and projected shadow length on open roads, including turns and crossing the threshold. Include the cost of updating caster state. These paused Linux software measurements establish neither moving FPS nor Windows performance.

## Moving camera and low sun

Starting from e7bd1cbc, use the same paused city and renderer as above. Increase the camera far plane to 130 m. Retain the 45 m sun range. Compare the default sun direction toward the light (−0.314, 0.743, 0.591) with a 12° sun elevation (−0.459, 0.208, 0.864). For each camera sample, let F be the normalized forward vector and L the direction toward the light. The trial restores a vehicle when its origin depth along F falls below

    45 + 9 + 6 × max(0, F dot L) / max(0.01, L.y)

Suppress above this limit plus 2 m. The 9 m extent and 6 m drop are trial allowances, unproven for long trailers or elevated parking. Scan visible parked roots and displays, recording only normal casters on nonzero layers when suppressing. Restore the recorded parts on return and at each pass end. Time from before the scan to the post-draw callback, excluding camera placement and image readback. This captures switching work and rendering with the simulation frozen.

For each pass repeat the initial pose four times before samples t = 0 through 31. Look along (sin yaw, −0.14, cos yaw). Both paths test rapid yaw changes with one camera pose per frame.

- **Townhouse stress path** uses eye (−30 + 0.35t, 2.4, −50 + 0.82t) and yaw 38° × sin(0.21t). It crosses geometry beside the police yard. Treat this as a culling stress test. All 64 final RGB pairs matched. The first daylight control included a 9.92 s stall. The warm control took 290.82 ms per frame against 303.28 and 316.31 ms for B. Under low sun A drifted from 286.66 to 368.38 ms around B at 303.26 and 304.83 ms. The scan switched up to 6,062 parts and took up to 8.33 ms. No consistent timing win.
- **Open road** uses eye (−79 + 0.82t, 3.8, 2.35) and yaw 75° + 35° × sin(0.21t). Capture one A and one B pass before each timed ABBA series. No image readback during the timed passes.

Open-road results, 32 frames per pass. The p95 is the 61st ordered sample of 64 per variant.

Sun | A1 / B1 / B2 / A2 mean ms | A / B p95 ms | Mean draws both variants | B scan mean / peak ms
--- | --- | --- | ---: | ---
Default | 349.88 / 353.90 / 306.93 / 367.80 | 513.07 / 414.06 | 19,068.69 | 0.39 / 2.15
12° | 342.16 / 364.49 / 338.11 / 384.27 | 449.63 / 470.65 | 21,188.19 | 0.41 / 3.12

All 128 timed A/B pose comparisons had identical draw counts. The trial still changed 232 parts per frame on average. In each series B1 was slower than A1 and B2 faster than A2. The low-sun images matched. Default samples 0, 2, 6 and 7 differed by 2, 2, 1 and 1 pixels respectively, with maximum channel deltas of 165, 114, 57 and 1. The capture passes had different warmup histories, so the cause of those differences is unresolved.

Reject the per-frame depth scan. Do not extrapolate the held-view gain to normal driving. A future test should first identify a sustained reduction along a playable route before paying for individual mesh switches.
