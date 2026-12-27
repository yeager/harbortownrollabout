# Bakery and library instance diagnostic

The previous [facade trim experiment](facade-trim-batch-warm-repeat-amd-20261220.md) merged surfaces. This check only instances byte-identical native surfaces with matching materials. It preserves local texture coordinates, normals and the original source meshes. It reads native mesh buffers back for comparison, so it remains a diagnostic. No grouping is enabled during gameplay.

Run from the project root using fresh absolute XDG directories and a focused graphical display.

```sh
profile=$(mktemp -d)
XDG_DATA_HOME="$profile/data" XDG_CONFIG_HOME="$profile/config" XDG_CACHE_HOME="$profile/cache" \
godot-4.8 --rendering-method gl_compatibility --resolution 960x600 \
  --script res://tools/station_frame_times.gd --fixed-fps 60 --render-thread safe -- \
  --drive --performance-settings --no-adaptive-graphics --view-130 --short-sun-shadows \
  --scale-3d-75 --frames=180 --no-radio --fixed-traffic-paint --dry-night --require-focus \
  --facade-instances
```

With the city held at each stop the check samples the original view, the candidate and the restored original. Each capture requires six consecutive matching draw and primitive counts after twelve settling frames. All three images must match byte for byte and the original counters must return. The diagnostic exits before timing summaries.

AMD Linux, pinned NG 26443087b, game d63c72c8. Fifty bakery cladding details formed seven groups. Seventy-five library roof seams, gutter supports and downpipe fittings formed seven groups.

| Drive frame | Original draws | Candidate draws | Original primitives | Candidate primitives |
| --- | ---: | ---: | ---: | ---: |
| 45 | 7,964 | 7,938 | 596,189 | 595,929 |
| 90 | 6,916 | 6,873 | 519,542 | 519,112 |
| 180 | 5,140 | 5,085 | 503,131 | 502,581 |

All three views passed. A separate 1280 × 720 close inspection excluded display loaves after 15 pixels in the right bakery window changed by over ten channel levels. With the loaves excluded all six bakery images matched exactly. Across the six library comparisons one pixel exceeded ten levels, with a maximum difference of 14. These separate views had fluctuating counters and are only visual checks.

No guarded timing result was accepted. Background CPU load exceeded the 0.25 core limit. A production decision still requires comparable timings and a cheaper way to identify duplicates during asset preparation. Draw savings alone do not establish a frame rate gain.

The ordinary run without the new option completed 180 focused frames and printed the normal timing summary. Player path 4016279594 and traffic trajectory 3530437085 matched the [previous Station drive](cyclist-animation-20261227.md). Its timings were not guarded.
