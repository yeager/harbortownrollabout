# Linux window shutdown and station drive

## Window shutdown

The southern quay test occasionally printed its patrol success message
and then stayed open. A debugger showed the main thread waiting for the
Wayland event thread, which was waiting for more input. The [fork fix](https://github.com/yeager/godot-ng/commit/e6772c0320d31c34f77dc4bb3d9fdc22ee3da6b9)
checks for shutdown after preparing the next read.

In the [four-frame check](https://github.com/yeager/godot-ng/blob/e6772c0320d31c34f77dc4bb3d9fdc22ee3da6b9/misc/harbortown/WAYLAND_SHUTDOWN.md),
six of 40 unmodified launches timed out after the final frame. All 40 patched
launches exited within six seconds. The candidate also exited successfully
after three graphical runs of `tests/south_quay.gd` at 960 × 760 and eight
window activation checks. These tests use native Wayland. The default local
desktop shortcut uses X11. The release engine pin remains unchanged.

## Station drive

This separate comparison covers all engine changes between the previous
local developer build and the new build. It cannot isolate any one change.
Game revision ff23881d ran on the Ryzen 9 9950X3D integrated Radeon with
Mesa 26.2.4 in a private Weston GL compositor. Each process used CPU cores
8–15 and 24–31, fresh XDG directories, the same shader cache and local
vehicle bodies. The compositor had no input seat. The window stayed
unfocused. The benchmark selected 960 × 600.

```sh
"$GODOT" --display-driver wayland --audio-driver Dummy \
  --rendering-method gl_compatibility --resolution 960x760 --windowed \
  --disable-vsync --fixed-fps 60 --render-thread safe \
  --script res://tools/station_frame_times.gd -- --drive --daylight \
  --no-radio --performance-settings --frames=240 \
  --csv="$OUT/frame.csv" --image="$OUT/view.png"
```

The fixed step controls simulated time. FPS below uses 1,000 divided by
the mean measured frame time in milliseconds. The screenshot follows
sampling. This is a Linux Wayland comparison only.

| Run | Godot NG | FPS | Median ms | p95 ms | CPU pressure after drive, 10 s average |
| --- | --- | ---: | ---: | ---: | ---: |
| 1 | 28e967b39 | 9.88 | 94.02 | 136.22 | 13.53% |
| 2 | e6772c032 | 15.53 | 59.82 | 112.03 | 8.12% |
| 3 | e6772c032 | 11.59 | 73.00 | 152.35 | 15.17% |
| 4 | 28e967b39 | 11.24 | 86.28 | 129.98 | 17.67% |

All 240 recorded positions agreed across runs. Player path checksum
3638368499 and traffic trajectory checksum 1137335023 matched at a
constant 0.75 render scale. The four final views showed aligned road,
ambulance and HUD geometry with differences in distant traffic colours.
Mean absolute RGB differences from run 1 were 0.041, 0.054 and 0.054
on a 0–255 scale.

Both newer runs had lower median frame times. The worst p95 was also
on the new build. Other builds were active and CPU pressure varied.
Repeat on a quiet machine before attributing an FPS improvement to the engine.
