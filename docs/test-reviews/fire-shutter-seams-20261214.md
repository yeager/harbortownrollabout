# Fire engine fixed shutter seams — 2026-12-14

The fire engine GLB has many individual narrow shutter seams. The locker script first reshapes each bay; then `FireLocker._batch_shutter_seams` combines only the fixed seams that share the same active material. Original nodes retain their names and transforms for inspection, but no longer render. The openable shutter's seams remain independent because the locker hides them one at a time as they pass the roof edge.

Verification on the pinned Godot-ng 4.8 engine:

- `tests/fire_engine_locker.gd` passed and counted 69 grouped fixed seams; it opened and closed the shutter, restored fittings, and checked work lights.
- `tools/fire_shutter_profile.gd` rendered the separate and batched versions with the same camera and light in the OpenGL Compatibility renderer. At 1280×800, the PNGs were pixel-identical (zero different pixels). Isolated draw calls changed from 703 to 635.
- `tests/fire_engine_bmw_contact.gd` passed: the fire engine stopped before both parked BMWs at 16 m/s and toppled the existing street lamp at 6 m/s.

The draw-call result applies to this isolated view only. It does not establish a city frame-rate gain or resolve the reported RTX 4060 Windows lag.

## Transform notifications while driving

Base 5af129db, AMD Linux, Godot NG 26443087b. The 69 original fixed seams had no rendering layers but still received transform notifications on every movement. Disable those notifications once the combined surface is attached. Leave its transform and those of the opening shutter's fittings live.

Run from the game directory, then repeat with `--flip` after `--motion`.

```sh
python3 tools/run_godot_scenario.py --timeout 120 -- taskset -c 10 godot-4.8 --headless --disable-vsync --fixed-fps 60 --script res://tools/fire_shutter_profile.gd -- --motion
```

Translate and turn the same stock fire engine in 40 blocks. Each block warms up for 20 frames and times 300 process frames including scene tree dispatch. Only the original fixed seams switch notifications, on for A and off for B. Both variants use the combined surface. Compare adjacent blocks in pairs.

| Repeated order | Median µs/frame A → B | Mean µs/frame A → B | Faster pairs |
| --- | ---: | ---: | ---: |
| ABBA | 31.022 → 28.683 | 30.990 → 28.615 | 20/20 |
| BAAB | 30.480 → 28.045 | 30.521 → 28.245 | 19/20 |

Mean time fell 7.7% and 7.5% for this isolated headless workload. City frame rate and Windows performance remain unmeasured.

The updated `tests/fire_engine_locker.gd` failed with the old notification flags and passed after the change. It checks the fixed originals, combined mesh, moving seams, supply hose and work lights. `tests/fire_engine_bmw_contact.gd` passed with a 20 mm stopping gap at both parked cars and toppled the lamp.

The graphical probe restores current transforms before displaying the original seams. On AMD Linux Compatibility it captured 1280 × 800 PNGs with 700 draws for separate seams and 632 for the combined surface. Both files had SHA-256 `583cec3fe9d010d09f63948717cdd0571ce36ecf2c3eb1efdf60eedc23169dbc`. Grouping already saved these 68 draws before this change.

## Retired reflective squares

Six checker bands replace 48 imported paint squares. The squares stayed hidden with movement notifications active. Disable the notifications after removing them from the shutter fittings. Keep all six replacement bands active, including the retracting one.

Append `--reflectors` to the motion command above to switch only the 48 squares. The fixed seam optimisation stays active. On the same Linux AMD machine four fresh runs gave these mean times in microseconds per frame.

| Order | Original | Revised | Faster pairs |
| --- | ---: | ---: | ---: |
| ABBA | 28.300 | 27.646 | 20/20 |
| BAAB | 28.208 | 27.642 | 19/20 |
| BAAB | 28.820 | 28.055 | 16/20 |
| ABBA | 28.041 | 27.498 | 20/20 |

This saves 1.9–2.7% in the isolated headless motion test. City FPS and Windows performance remain unmeasured. Using the profile camera and lighting, rotate the truck to 0, 0.22, −0.28 and π radians with the shutter closed, partially raised, open and closed respectively. After twelve settled frames each 1280 × 800 Compatibility PNG matched byte for byte with notifications enabled and disabled. The locker and parked-car contact tests passed.
