# Tram platform parking checks and wash entrance

## Rejected crossing cache

At cc06d48b, an AMD Linux experiment separated mobile road users from parked bounds at the eight tram platform lanes. It reused parking intersections while the complete bounds array remained equal. A fresh Godot NG 26443087b process compared 1,000 perturbed parking positions with the original scan. All occupied lane arrays matched. All eight lanes also passed in-place movement, removal, duplicate occupancy and mobile-only checks.

With 76 parked bounds and 24 mobile users, four original and four cached blocks of 2,000 scans in ABBA BAAB order averaged 13.63 and 4.41 µs per scan. Changing a single bound on every scan raised those costs to 13.68 and 16.26 µs respectively.

The 180-frame Station drive at 960×600, dry midnight, 130 m range, 75% scale and short sun shadows matched every route row, draw and primitive count and the final PNG hash. Original and candidate median frame times were 33.00 and 35.99 ms, with median update times of 6.47 and 7.14 ms. This single unguarded pair cannot attribute a regression or establish a gain. The small stationary savings, extra moving cost and added state did not justify keeping the patch. No Windows claim.

## Wash entrance

The original tram script also reproduced the sign overlap at (-106, -8.03). The wash apron extends from x = -118 to -105.2. The westbound 30 sign now uses the same width as the apron and stands half a metre east of its edge at x = -104.7. That leaves 0.36 m between the 0.28 m footing and the asphalt.

The first daylight view showed the relocated sign obscuring the fuel station arrow. Moving the direction board 6.5 m east separated both signs in the final AMD OpenGL approach view. Fresh tram_signals and wash_hall runs passed, including all six crossings, eight signal phases, sign footing and support checks, both wash directions and oversize protection.
