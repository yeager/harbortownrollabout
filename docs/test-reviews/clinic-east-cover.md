# Eastern clinic road shader preparation

Use the [eastern drive](clinic-east.md) on 0dfb5b4c with the same 150 frames, daylight, traffic and range. Frame numbers below start at one. Only the diagnostic used the [instrumented bind timer](supercar-city.md#attribution) at pinned revision 26443087b. The product comparisons used the locked Linux Compatibility build under Xvfb with eight llvmpipe workers at 960 × 600.

## Choosing the sample

The diagnostic mapped the engine cover on the telehandler to geometry 22793 and material 9015. The frame 53 opaque bind took 103.565 ms with specialization 26477183. Frame 60 had a 26.816 ms bind on construction rebar, geometry 20915 and material 5312, specialization 26477175. Individual binds account for only part of the frame.

First trial in fresh game profiles with the same Mesa seed as the eastern drive. Sampling both surfaces during preparation eliminated 1,912,832 and 2,473,984 bytes of draw-thread writes at the two markers on both repetitions. Preparation through the first post-draw averaged 4.95 s against 3.68 s. The actual unmodified 1280 × 720 splash and menu already generated the rebar cache entry f2e328ac. Repeating the drive with that cache eliminated the second write even without the change. Discard the extra rebar sample.

## Engine cover only

Copy only the Mesa cache and Godot shader_cache from that unmodified menu run to separate fresh XDG paths per launch. The candidate draws the existing hood mesh with its live enamel material outside the street spot beam in the existing temporary viewport. No additional viewport or persistent game object is required.

| Run | Frame 53 ms | Frame 60 ms | Frame 93 ms | Mean ms | p95 ms | Preparation ms |
|---|---:|---:|---:|---:|---:|---:|
| Original A1 | 404.71 | 105.45 | 346.44 | 97.69 | 116.43 | 1193.90 |
| Hood B1 | 78.66 | 64.92 | 266.84 | 90.02 | 109.07 | 1247.75 |
| Hood B2 | 80.33 | 73.93 | 347.21 | 103.70 | 117.22 | 1627.78 |
| Original A2 | 415.67 | 103.14 | 339.61 | 101.56 | 123.28 | 1245.99 |

[Frame samples](clinic-east-cover.csv). Frame 53 had 3,187 draws and 473,934 primitives in every run. Draw-thread running time dropped from 376–388 to 55–58 ms. Both controls wrote over 1.9 MB on this frame. Both candidates wrote zero. Shader cache file 68f9652d appeared during both control drives and before either candidate drive. Preparation through the first post-draw cost an additional 54 and 382 ms in the two pairs. This measures a preparation pass in the benchmark, not full startup time. The mean frame time changed direction between pairs. Keep the change for the smaller driving hitch. No general FPS or Windows claim.

All four final RGB captures matched, with identical sampled player positions, graphics settings, traffic trajectory 1527589459 and player path 317379155.

The graphical equipment scenario checked one live cover mesh with its original material outside the beam. No warmup viewport remained. The 1280 × 720 menu PNG matched the unmodified splash run byte for byte.

## Remaining hitch

The separate surface-loop diagnostic on the same cache seed reported 272.607 ms at frame 93. Two calls on geometry 18479 at (-389, -0.215, -19) took 47.763 ms for bark and 158.752 ms for the first foliage surface. Mesh and material indices matched the deciduous Kajträd mesh, materials 1823 and 1824. This timer includes draw submission. The mesh has multiple owners. Both product candidates still stalled at this marker with no draw-thread writes. Check the first use of this vertex layout before adding more equipment samples.
