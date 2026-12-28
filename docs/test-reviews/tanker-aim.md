# Watering gun aim and dry-cell search

The previous jet endpoint stayed fixed in plot coordinates when the truck moved or the turret changed heading. Resuming a spraying checkpoint set it to the plot origin. The stream now uses the current barrel direction, with an initial horizontal reach of eight metres from the swivel. It follows the selected cell's range once aligned. Enabling the pump or changing mode places the droplets immediately. The saved format is unchanged. The spray is visual while turning and only wets cells upon alignment.

[Matched views](../verification/tanker-aim.jpg) compare the old endpoint on the left with the new heading on the right. The first pair follows checkpoint restoration. The second simulates a 1.65 radian turn away from a previous aim point. Linux Godot NG 26443087b, Compatibility, llvmpipe at 960 × 760.

The search skips wet spans using PackedByteArray.find and narrows each row to the best remaining reach. Row order and the strict 1.2–11 m limits are unchanged. A local headless comparison against 0c2bb9b5 matched all 2,048 target results, including unreachable points and tied distances. Seed 293, 512 origins per wet fraction, random masks per comparison. Timing used the final mask for each fraction and the same 512 positions per block in ABBA BAAB order. Mean microseconds per lookup include setting the turret position.

| Wet fraction | Original | Revised |
|---|---:|---:|
| 0% | 96.46 | 17.61 |
| 50% | 63.97 | 11.61 |
| 95% | 26.46 | 4.45 |
| 100% | 20.94 | 0.46 |

The lookup runs at most ten times per second while spraying in gun mode. These are CPU timings for the search alone. No whole-frame or Windows gain was measured. The committed regression compares 128 seeded cases with a full scan. The graphical run also checks all 60 droplets after resuming and at opposing turret angles.

The visual stream can extend past the nursery wall before the first target lock. The droplets have no obstacle collisions. Headless and graphical mission tests passed, including rear fan coverage, watering completion, restore and reset. Workplace selection passed.
