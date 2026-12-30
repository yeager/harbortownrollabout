# Rear camera on the integrated Radeon

## Hardware comparison

The [wide rear sweep](../model-reviews/early-fleet.md#black-suv-rear-lights-and-paint) was repeated on the AMD workstation with Godot NG 26443087b, Linux, X11, Compatibility, RadeonSI on Ryzen 9 9950X3D, Mesa 26.2.4, normal render threading and vsync off. The first window expanded to 3840 × 1080 and was stopped. Both measurements below used a verified 960 × 760 window at 1.0 render scale. The earlier llvmpipe results describe software rendering.

Select the Luxury SUV in a fresh profile with seed 74 and traffic color offset zero. Pause simulation in daylight, hide the UI, switch off adaptive resolution and use a 45 m far plane. The target is (0, 1.04, 0) in vehicle coordinates. Sweep the eye offset horizontally from (−3, 1.2, −6.8) to (3, 1.2, −6.8) in eight steps. A restores the imported rear meshes from b04494ad, the original body parameters and double-sided materials on the affected parts. B uses 0b0fdec2 with the new housings, guides, finish and 186 closed surfaces. This isolates those changes in the same live vehicle.

Four warmup blocks precede eight blocks per variant in ABAB BAAB BABA ABBA order. Reverse the order in the second process. Each block settles for 16 frames and measures four eight-frame sweeps. Godot reports viewport GPU time asynchronously. Use block averages for wall time and all 256 samples per state for GPU time. The first run saved images in its last two blocks. The reverse run saved them during warmup.

| Run | Mean wall ms A → B | Median block ms A → B | Mean GPU ms A → B | Median GPU ms A → B |
| --- | ---: | ---: | ---: | ---: |
| Forward | 9.867 → 9.915 | 9.954 → 9.923 | 9.649 → 9.644 | 9.692 → 9.658 |
| Reverse | 9.830 → 10.055 | 9.819 → 10.102 | 9.690 → 9.798 | 9.636 → 9.700 |

The large software timing difference did not reproduce here. Mean wall time still rose by 0.048 and 0.225 ms respectively. The GPU differences changed direction between runs. This does not establish a speedup or predict Windows performance.

![Original above and revised below at three points on the Radeon sweep](../verification/suv-radeon.jpg)

## Rejected wheel change

A separate experiment grouped five fasteners per rolling hub on the black SUV, police car, taxi and blue and silver traffic SUVs. The live scene contained 13 eligible hubs. Toggle the 65 original parts against 13 groups with the same materials. Compare the rear sweep above with a wheel close-up aimed at (0.9, 0.37, 1.4875), sweeping the camera offset from (0.88, 0.16, −0.22) to (0.88, 0.16, 0.22) over one revolution. Use the same block lengths and reverse both camera and variant order in a second process.

Grouping with a distance step of 1.6 added about 1,006 submitted primitives per rear frame. A finer step of 1.05 reduced that overhead to about 350 and saved about 28 draw calls. The table shows the finer trial.

| Camera | Mean wall ms, original → grouped | Reverse run | Mean GPU ms, original → grouped | Reverse run |
| --- | ---: | ---: | ---: | ---: |
| Rear | 10.252 → 10.296 | 9.525 → 10.063 | 9.987 → 10.069 | 9.374 → 9.648 |
| Wheel | 15.081 → 13.184 | 14.979 → 14.410 | 12.914 → 12.307 | 13.008 → 12.650 |

The three initial rear samples matched exactly. Comparing all eight positions in the reverse run revealed changes at positions 2, 3, 6 and 7, counting from one. Each affected frame changed five to seven pixels by up to 82 levels per channel. Wheel close-ups differed by at most two levels. The close-up gain did not extend to the driving view, so the five vehicles retain their individual fasteners.
