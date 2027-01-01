# Moving ambulance fittings

The stock player and traffic ambulances each carried 166 exterior and 16 patient-compartment meshes twice. Setting the originals to layer zero prevented drawing but left the moving scene tree to update them. Release those direct leaf nodes after the [combined surfaces](ambulance-trim-grouping-20261213.md) are ready. Keep wheel hardware separate and let the existing trim profiler retain its comparison set. This change concerns the stock ambulance, with local replacement bodies disabled.

## CPU measurements

Linux AMD, Godot NG 26443087b. Run with fresh XDG paths and repeat with `-- --flip` appended.

```sh
taskset -c 6 godot-4.8 --headless --disable-vsync --fixed-fps 60 --script res://tools/ambulance_motion_profile.gd
```

The test moves and turns two imported ambulances through identical poses. Each of 40 alternating ABBA blocks warms up for 20 frames and times 300 frames, including engine frame dispatch. Results in microseconds per frame for the pair.

| Order | Retained median | Removed median | Retained mean | Removed mean |
| --- | ---: | ---: | ---: | ---: |
| ABBA | 80.31 | 57.75 | 79.82 | 57.83 |
| BAAB | 80.12 | 57.60 | 81.26 | 61.30 |

The median block cost fell by 28% in both orders. The full station drive did not demonstrate a movement-phase improvement. Temporarily detaching just the player sources in alternating 25-step blocks over 1,200 measured steps gave movement totals of 1,345.8 vs 1,353.4 ms and 1,334.6 vs 1,355.0 ms (retained vs detached). That script timer ends before engine frame dispatch. These measurements establish neither rendered FPS gains nor Windows performance.

## Correctness

- Seed 74, 10 warmup and 1,200 driving steps at 60 Hz. The final player and traffic builds both had the combined surfaces and no layer-zero fixed copies. Displacement was 129.2353 m. Vehicle, pedestrian, ferry and mooring state matched both preliminary runs (digest prefix `cb5fccb53246`). Tram state matched separately (`dec09dc7327e`).
- Six 960 × 760 Compatibility views on llvmpipe with identical camera poses and lighting before and after. Front, three-quarter, side, rear and two night views had identical draw and primitive counts. OpenCV found 1, 2, 0, 1, 0 and 0 differing pixels respectively, all in the background. Maximum channel change 55/255. The machine's GPU was busy with another workload.
- `ambulance_fittings` compares the combined arrays and materials with and without the source nodes, checks each retained name and verifies the imported triangles and detail levels. `ambulance_wheels` checks both running bodies and rotating hubs. Seating and emergency traffic scenarios cover occupants and traffic responses.
