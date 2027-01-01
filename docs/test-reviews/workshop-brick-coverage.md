# Workshop brickwork and open service bays

The lintel and three brick piers each contain a smaller occlusion box. Each stays inside its opaque mesh and uses the existing camera guard. Neither shutter contributes a box. Renderer defaults, collision bounds and workshop geometry are unchanged.

## Visibility and interaction

The building occlusion scenario checked 159 occluders, including the four new boxes and clearance from both gate volumes. The paint workshop scenario passed entry, repainting, automatic shutters and save restoration. For the graphics check, compare the four boxes disabled, enabled and disabled again at 16 positions, with closed shutters outside and open shutters inside. All frames matched their corresponding baseline.

```sh
godot-4.8 --display-driver wayland --audio-driver Dummy --rendering-method gl_compatibility \
  --resolution 960x760 --windowed --disable-vsync --fixed-fps 60 \
  --script res://tests/building_occlusion.gd -- --police-occluder --service-views
```

## Moving camera

Local Linux, Godot NG 26443087b, Mesa 26.2.4 on Ryzen 9 9950X3D integrated graphics, Weston, same renderer and window settings as above. Pause at daylight with adaptive resolution off and the interface hidden. Use a 55 degree field of view and 95 m far plane. Relative to the lintel center, start at the offsets below. Aim at (0.8x, y, 0) relative to that center. Move along X in 8 cm increments to 32 cm and back six times. Open both shutters for the interior view.

Each block warms up for 16 frames and measures 48 frames before image readback. Toggle only the four workshop boxes. Run off/on, off/on, on/off, on/off, off/on and invert the order in a fresh process. Discard the first pair for each view. Values are median block means in milliseconds per frame, off → on.

| Position (m) | First run | Reversed order | Approx. draws/frame |
|---|---:|---:|---:|
| Elevated (0, 0, −8) | 20.77 → 14.43 | 21.83 → 16.31 | 3,082 → 1,528 |
| Center pier (0, −2, −4) | 18.69 → 15.85 | 17.23 → 14.22 | 3,210 → 2,422 |
| Interior (−4, −2, 5) | 10.52 → 10.82 | 25.94 → 24.67 | 537 → 397 |
| Oblique (−3, −2, −10) | 16.87 → 18.86 | 14.93 → 15.75 | 3,280 → 3,235 |

OpenCV found zero differing pixels between the ten return frames per view in each process. The elevated and center views consistently took 25–31% and 15–17% less frame time respectively. Interior timing varied substantially. The oblique approach showed a slowdown in both short runs despite saving about 45 draws.

A follow-up isolated the oblique path with 192 frames per block and eight measured blocks per state after a warm-up pair. Median time was 16.82 → 16.43 ms, with 3,243 → 3,220 draws. All 18 return images matched. The direction changed within the observed timing variation, so there is no reliable speed result for this view.

The reversed process needed termination after saving all 40 frames and timing rows when it stalled on shutdown. The longer follow-up exited normally. These paused camera checks do not establish citywide driving performance, Windows performance or Forward+ behavior.

![Elevated and center approaches above the open interior and angled street views](../verification/workshop-brick-coverage.jpg)
