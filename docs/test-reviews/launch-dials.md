# Motorboat instrument cost

The speedometer refresh also runs while the launch is docked. Remember the last exact speed and RPM together. Rebuilding the instruments or changing translations invalidates the pair. The moving needles, hubs and eight labels follow the existing ticks at 12 m with a 1 m margin. The faces and trim rings retain their original range.

Run tests/boat_helm_fit.gd and tests/vehicle_localization.gd headless using the pinned engine and fresh XDG paths. Both passed, including an RPM-only change, a speed-only change, the repeated stop and all seven languages.

## Reproduction

Use Linux Godot NG 26443087b Compatibility, llvmpipe with eight workers, 960 × 760. Seed 74, start the city, disable gameplay processing and hide UI. Aim a 55° camera with 80 m far plane at launch-local (0.2, 0.784, 0). Use eye offsets (0.2,1.05,0.7), (-3,4,8), (-5,5,14), (10,6,13), (-15,8,18), (4,5,-18). Set only the twelve runtime details to 12, 0, 0, 12 m at each pose, waiting five drawn frames per block. Zero means unlimited. Save the last frame for each mode and compare the RGB bytes before resizing.

For CPU timing use a temporary subclass of main.gd with the original method from 76c28666 renamed to previous. Instantiate the subclass directly. Replacing an already constructed scene script left orphaned nodes in an earlier scratch run. Measure 20,000 calls per block with Time.get_ticks_usec in ABBA BAAB order. A is the original method. Test zero RPM with speed held at zero, then speed cycling from 0 to 5.95 m/s in 0.05 increments. Report the median of four block means per variant. This isolates script work without drawing between calls.

## Results

The clean run recorded 0.993 to 0.081 microseconds per call at rest and 1.171 to 1.338 with continuously changing speed. The extra comparisons and assignments cost a small amount while accelerating. No overall FPS or Windows result is inferred.

[Unlimited on the left, range limited on the right](../verification/launch-dials.jpg). The two closest views held at 2,762 and 2,259 draws. Farther views fell from 1,763, 2,492, 2,013 and 3,322 by 16 draws each. Only the fifth view differed in RGB, at pixel (482,380) on the gauge cluster. The earlier opposite order also saved 16 draws in all four distant views, with one pixel differing in each of the third and fifth views. The corrected benchmark exited without resource errors.
