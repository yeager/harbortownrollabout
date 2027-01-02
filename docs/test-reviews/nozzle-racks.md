# Fixed fuel nozzle racks

Earlier trials grouped one face at a time. Both sides of a dispenser have the same layout, so a single rack can serve six holders. A trial that merged meshes by colour changed highlights. The retained version groups only identical meshes with the same material. Each dispenser still culls separately. The four dispensers share 11 MultiMesh resources through 44 views in place of 288 fixed parts. Including the four rack roots, this saves 240 scene nodes. Hoses, coloured grips and distance limits on small fittings remain independent.

## Comparison

[Raw blocks](nozzle-racks.csv) cover two Linux launches on a Ryzen 9 9950X3D with integrated Radeon graphics. NG e6772c032 ran Compatibility at 960 × 760 under headless Weston on CPUs 8–15 and 24–31. Vsync and adaptive resolution were off. The window reported no focus. These results cover the forecourt renderer only. Desktop gameplay and Windows performance remain unmeasured.

The first launch used the original fed9211a holders and a prototype rack per dispenser. The second started with the installed shared racks and reconstructed separate instances from their transforms. Both modes stayed in the tree and only the active set was visible. The second launch reversed the order.

The city used seed 74, the police occluder, fitted bodies, 60 warmup steps and 360 throttle steps at 60 Hz. Simulation then paused with the interface hidden. The west and east targets were at X −137 and −127, Y 1.295 and Z 12.79. The camera sat 0.45 m higher with a 52° field of view and 0.04–45 m clipping range. The CSV gives horizontal offsets and lighting. Each view began with a still per mode, then two ABBA BAAB sequences. Each block settled for six frames before 32 timed frames covering one sinusoidal sweep of ±1.35 m along Z.

Frame time measures post-draw intervals. CPU and GPU columns average viewport render measurements. Draws and primitives come from the last frame. Adjacent blocks form pairs. Percentage changes use the median of paired ratios. Image comparisons use the original separate nodes from launch one and the installed racks from launch two.

## Results

| Run | Pairs | Faster frames | Frame change | Render CPU | Render GPU |
| --- | ---: | ---: | ---: | ---: | ---: |
| Prototype | 80 | 44 | −2.82% | −4.46% | −1.34% |
| Installed, reversed | 80 | 46 | −3.55% | −2.99% | −2.17% |
| Combined | 160 | 90 | −3.41% | −3.38% | −1.73% |

Per-view median draws fell by 244–488. All four night views improved in both launches by median block time. Daytime results varied. At 18 m west the installed comparison went from 17.01 to 17.33 ms. The two launches differed considerably in absolute time, so compare modes within a launch.

Four image pairs were identical. The nearest view changed 21 of 729,600 pixels by up to three levels per 8-bit channel. Each other view changed at most six pixels by up to two levels. Day and night inspection showed the same holsters, guards and display. The geometry and appearance scores remain unchanged.

The pump_prices scenario checks that each of the 11 resources is reused four times and verifies fittings relative to their original holder poses, including the bolt heads, outlet and both side walls. Run it with the default settings and with --experimental-pump-instancing.

Both settings passed all eight displays and 24 nozzle prices in seven languages on pinned NG 26443087b headless and NG e6772c032 with graphical rendering.
