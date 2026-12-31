# Rolling spoke instancing

Base 42005d8d. [Per-block results](rolling-spokes.csv). The [red rally coupe](https://commons.wikimedia.org/wiki/File:1985_Audi_Coup%C3%A9_Quattro_in_Audi_Sport_livery.jpg) and [crew cab pickup](https://commons.wikimedia.org/wiki/File:2019_Ram_1500_Laramie_Crew_Cab_rear_2.18.19.jpg) illustrate wheel placement. The comparison target was the existing in-game finish and silhouette.

## Candidate

The earlier inactive wheel experiment merges metal trim, valves and hubs. Instead test a MultiMesh per tyre with only its direct spoke children. They have separate imported resources but identical untextured finishes and identical sorted triangle vertex positions within each wheel. Imported normals differ by less than 0.00016 in vector length after sorting by position. UVs differ. Keep the first spoke's mesh, native LODs and active material, using each original local transform under its own tyre. Keep brakes, bolts and valves separate. The coupe has 15 spokes per wheel and the pickup eight.

## Method

Linux Godot NG 26443087b on AMD Raphael, Compatibility, 960 × 760, private Weston display, fresh profiles, stock vehicles, seed 74, adaptive resolution off. Start the city, freeze processing, hide the interface and select the vehicle from the menu. Leave the chassis stationary. Measure camera positioning, wheel rotation and steering through frame_post_draw with uncapped rendering. These tests exclude physics and traffic simulation. A uses the originals and B the instances. Use ABBA BAAB, then BAAB ABBA in a new launch. Each block restarts wheel rotation at 0.122 radians times frame index and front steering at 0.35 radians times the sine of a full cycle.

For the orbit series hide the inactive geometry. Run card 27 then 26. Reverse car and view order in the second launch. Use 46° vertical field of view, 85 m far plane, 12 warm frames and 64 measured frames. Aim at vehicle point (0, 0.71, 0) except for the close view aimed at wheel zero. Add (0.32, 0, 0.33) times normalized progress to the eye offset.

| Vehicle | View and initial offset from body aim in metres | Mean ms A → B | Reverse ms A → B |
| --- | --- | ---: | ---: |
| Rally coupe | 0 front (3.2, 1.15, −3.8) | 7.102 → 6.757 | 7.199 → 7.421 |
| Rally coupe | 1 rear (−2, 1.45, 5) | 14.230 → 13.868 | 13.696 → 12.027 |
| Rally coupe | 2 close (1.7, 0.3, −1.7) | 6.259 → 6.011 | 5.976 → 6.213 |
| Pickup | 0 front | 7.887 → 7.584 | 7.526 → 7.843 |
| Pickup | 1 rear | 14.415 → 15.699 | 14.956 → 12.400 |
| Pickup | 2 close | 5.924 → 5.873 | 6.297 → 6.656 |

OpenCV comparisons of the last frame in each orbit view differed by at most two channel levels. The pickup showed no repeatable throughput gain. Only the rally rear view improved in both orders.

## Chase camera

On the coupe remove the unused set from the tree between blocks to avoid updating hidden transforms. Use the game's camera update with snap enabled, orbit angle 0.18 radians times the sine of one cycle, 24 warm frames and 100 measured frames per block. The camera starts at (0, 6.75, 10.5), 58° vertical field of view. A short 25 m far plane reduced mean wall time from 4.740 to 4.495 ms in one launch and increased it from 4.190 to 4.381 ms in the other.

Restoring the normal 220 m far plane, the first launch went from 16,465 to 16,350 mean draws and 26.829 to 26.035 ms. Reversing the order gave 16,420 to 16,311 draws and 26.076 to 29.924 ms. In that second launch even the original blocks ranged from 18.113 to 32.274 ms. All four chase comparisons matched exactly on the final frame. Intermediate frames were timed without image comparisons.

Keep the current renderer for both vehicles. Fewer submissions did not reliably improve frame time. Reconsider if a profile isolates wheel transform costs or submission overhead with lower variance. These results do not measure Windows performance.
