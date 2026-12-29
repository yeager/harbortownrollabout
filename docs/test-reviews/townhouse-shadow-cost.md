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
