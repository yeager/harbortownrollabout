# Loose props and Physika

The [Physika Godot guide](https://github.com/voyager-so/physika/blob/main/docs/game-engines.md)
describes playback of baked animation. The [licence breakdown](https://github.com/voyager-so/physika/blob/main/LICENSE)
separates the standalone Python package from the Blender add-on.
Only the offline reference generator needs Physika. No solver, add-on,
Python wheel or baked asset ships in the game.

## Reproduce the reference

Use an isolated Python environment with `physika==0.6.0` and pass a fresh
output directory outside the project. Each distance gets a take, a CSV of
vertical displacement in metres and a GLB animation.

```sh
python tools/bake_loose_prop_reference.py "$HOME/.cache/harbortown-physics/first-run"
```

The test represents a bin as an upright box moving across flat pavement.
A 60 Hz bake with ten substeps uses zero damping and zero friction to
isolate the vertical trajectory. The floor has restitution 1 and the box
has restitution 0.49. This is a gameplay choice based on the former
second hop reaching 24% of the first height. It does not measure the properties
of plastic, rubber or asphalt. The same coefficient applies to cones.

The existing sweep chooses a landing point and flight duration. For a
flight of length T seconds, the first arc lasts T / 1.49 and the second
uses the remaining time. Both use gravity of 9.81 m/s². Tilt now follows
height in metres, so a short throw also leans less. The game retains
horizontal easing, terrain sampling, its check for people entering the
path and an upright stop after two hops. The reference can continue to
slide and bounce after that point.

## Verification

Use the matching 60 Hz import rate to retain the contact frames. The
default 30 Hz import interpolated odd frames and missed one by 24 mm.
The following command compares all 61 vertical samples in each GLB
against its CSV and checks the two-hop calculation through landing.

```sh
godot-4.8 --headless --script res://tools/check_loose_prop_reference.gd -- \
  "$HOME/.cache/harbortown-physics/first-run"
```

On pinned Godot NG 26443087b the 60 Hz replay matched all 244 sampled
heights within 0.1 mm. A second check ran the previous and revised
`loose_props.update` at 60 Hz on flat ground for the same displacements.
Errors below are absolute vertical differences from the Physika box
during the game's two hops. The old peak was always about 480 mm.

| Throw | Revised peak | Previous mean error | Revised mean error | Revised max error |
| --- | ---: | ---: | ---: | ---: |
| 0.5 m | 127 mm | 175.5 mm | 1.2 mm | 2.6 mm |
| 1.7 m | 215 mm | 131.1 mm | 1.6 mm | 3.4 mm |
| 2.5 m | 286 mm | 95.3 mm | 2.4 mm | 7.3 mm |
| 3.2 m | 357 mm | 61.0 mm | 2.4 mm | 6.7 mm |

The pinned road rebound scenario passed forward and reverse contacts,
bin and cone landings, pedestrian protection and rider checks. Its
two reference samples per throw run without external software. The
comparison does not validate lateral forces, angular momentum or
real-world collision safety.

## In-game comparison

In a controlled 2.5 m throw outside the kiosk on Linux Godot NG e6772c032,
the bin rose [479 mm before](../verification/bin-bounce-before.png)
and [286 mm after](../verification/bin-bounce-after.png) at tick 14.
The second hop reached 69 mm at tick 36. At tick 48 both captures were
byte-identical with the [bin upright](../verification/bin-bounce-landed.png)
at the same position. The test scheduled a clear flight to isolate the
animation. The road scenario separately exercised vehicle contact.

For a negative control, replacing the frame 8 CSV height of the 0.5 m
throw with 0.7 m caused the checker to reject that take and exit with code 1.
