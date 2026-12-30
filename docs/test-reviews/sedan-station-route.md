# Sports sedan on the station approach

## Question

Did the [continuous windscreen seals and raised wipers](../model-reviews/early-fleet.md#sports-sedan-windscreen-seals) make the rear view slower? The earlier stationary comparison lost focus. A first desktop driving attempt paused after focus loss at the junction while the workstation was under heavy load. Exclude that attempt. On a private Weston Wayland surface the focus probe also returned false. Xwayland inside the same GL kiosk provided focus with hardware acceleration, without using the desktop keyboard.

## Controlled replay

Run 96945bdc with pinned Godot NG 26443087b on Linux, Compatibility, Ryzen 9 9950X3D integrated Radeon, Mesa 26.2.4. Use a fresh game profile and a shared Mesa shader cache. Start Weston 16 headless with GL rendering, kiosk shell, 960 × 760 output and idle timeout disabled. Start rootful Xwayland on this private display, then run Godot with X11, dummy audio, vsync off, no frame cap and render scale 1.0. Godot warned that X input method initialization failed. The replay uses a scripted accelerator.

Select road ID 6 from the gallery with seed 74 and traffic colour offset zero. Fix daylight at noon, hide the UI and disable adaptive resolution. Set the far plane to 45 m as in the original comparison. This clips the road at the horizon in the inspection images. Set the player's X to −55 m in the starting lane and snap the game camera. Drive forward at 60 simulation steps per second.

Record the last 48 transforms ending at each zero-based step below for the player, chase camera, player wheels, ambient traffic, tram road cars and pedestrians. Replay those transforms in the same scene, refreshing the camera guard every frame. Other simulation and animations stay at their end-of-segment state. Reject a paused segment or one with less than 0.5 m net displacement. These measurements include transform submission and rendering. They exclude the gameplay update.

| End step | Start X, m | End X, m | End speed, m/s |
| ---: | ---: | ---: | ---: |
| 90 | −54.199 | −51.613 | 4.42 |
| 170 | −48.729 | −43.101 | 8.30 |
| 250 | −38.518 | −31.990 | 8.33 |
| 310 | −30.184 | −23.657 | 8.33 |

A shows the 20 seal pieces and four wiper parts from the 80dc4fde import. B shows two seals and four wiper parts from 96945bdc. Both sets share the same parent. Change only their visibility. For each segment warm up with ABBA, measure ABBA BAAB, then invert all choices in a fresh process. Discard the first 16 frames of each block. Require focus for the remaining 32. Save image pairs during warmup only, at offsets 16, 32 and 47. See the [block data](sedan-station-route.csv).

![Revised sedan at offset 32 of each segment in driving order](../verification/sedan-station-route.jpg)

## Measurements

Both runs produced transform digest `3af52b729b68fb363580c84e59cc38311942af2d00a5b3998d0f140b3cbe7b81` and retained focus for all 2,048 measured frames. In 24 paired RGB comparisons, 36–63 pixels differed per 960 × 760 image, mostly along the windscreen. Up to four changed above row 400 in the background. Eight of the 24 comparisons across processes with the same trim also showed differences.

Each arrow goes from the previous trim to the revised trim regardless of test order.

| Order | End step | Mean wall ms | Median block ms | Mean GPU ms | Mean draws |
| --- | ---: | ---: | ---: | ---: | ---: |
| Forward | 90 | 34.860 → 30.409 | 36.267 → 29.240 | 21.376 → 17.962 | 10,739.6 → 10,715.3 |
| Forward | 170 | 31.885 → 34.526 | 34.244 → 36.836 | 19.551 → 21.186 | 11,990.9 → 11,951.0 |
| Forward | 250 | 28.315 → 28.264 | 29.152 → 28.073 | 17.220 → 18.468 | 10,223.9 → 10,188.7 |
| Forward | 310 | 28.459 → 24.424 | 28.291 → 22.445 | 17.209 → 15.266 | 9,198.8 → 9,164.4 |
| Forward | all | 30.880 → 29.406 | 31.675 → 28.073 | 18.839 → 18.220 | 10,538.3 → 10,504.9 |
| Reverse | 90 | 28.976 → 27.318 | 29.096 → 26.769 | 17.257 → 16.228 | 10,751.3 → 10,703.6 |
| Reverse | 170 | 27.500 → 31.898 | 26.754 → 32.917 | 17.380 → 20.218 | 11,987.0 → 11,954.9 |
| Reverse | 250 | 28.062 → 30.343 | 29.478 → 30.523 | 17.476 → 17.805 | 10,224.7 → 10,187.9 |
| Reverse | 310 | 27.386 → 27.286 | 28.604 → 28.010 | 15.176 → 15.868 | 9,200.4 → 9,162.8 |
| Reverse | all | 27.981 → 29.212 | 28.564 → 29.539 | 16.822 → 17.530 | 10,540.9 → 10,502.3 |
| Both | all | 29.430 → 29.309 | 29.152 → 29.397 | 17.831 → 17.875 | 10,539.6 → 10,503.6 |

The revision saved 36 draws on average. It was faster in 8 of 16 adjacent comparisons in the first run and 9 of 16 in reverse. Steps 90 and 310 were faster in both orders, while step 170 was slower in both. The overall mean changed direction with order and the workstation had concurrent workloads. These runs establish no reliable frame time improvement or regression. They cover Linux only.

## Station draw cost

After timing, freeze the car with the previous trim at step 310 and remove and restore each group using the method in `tools/start_draw_inventory.gd`. Of 9,712 draws, the parked ladder truck accounted for 1,793, the parked fire engine 1,312, traffic 1,028, the player 785 and the station building 555. All counts returned to baseline. The open bay exposes the trucks to the chase camera. Hiding both vehicles behind the station wall would change the image.

The separate inventory screenshot failed because the cache directory was missing. All 48 comparison captures had already succeeded. After creating the directory, a diagnostic drive with the revised trim skipped the timing blocks and saved the image successfully. It reached the same camera pose with 9,676 draws and reproduced both truck counts exactly. The transform digest differed, so this extra run is excluded from the timing comparison.

For the next test, isolate repeated ladder parts in the moving section. Compare against the original at the open bay and during rescue. The [small fittings trial](fire-truck-fittings-20261227.md) already showed that combining unrelated parts can increase the number of submitted triangles.
