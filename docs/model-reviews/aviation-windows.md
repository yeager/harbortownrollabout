# Aviation museum frontage

[Before on the left and after on the right](../verification/aviation-windows.jpg). The [AKS US Coast Guard hangar](https://www.aksinc.com/uscg) shows narrow dark glazing between metal sections. The museum keeps its own entrance and bay spacing. Its previous bright cyan panes looked illuminated in shade. Each of eight opaque bays now shares a shader that draws a central mullion, metal lip, rubber seals and shaded blue glass. The sky gradient is an approximation. The original projecting center bars lose their side profile.

Initial frontage score 55/100. Shape 65, detail 60, color 65, material 60, likeness 55, integration 70. The large flat wings and unbroken fascia lacked the reference's panel rhythm. This review excludes exhibits and interiors.

## Moving camera check

Pinned Godot NG 26443087b, Linux Compatibility, llvmpipe, 960 × 760, paused daylight city. Keep wall occlusion enabled and switch between the original 24 pieces and eight replacements. Move from local x −30 to +30 in 1.25 m steps at y 3 and z −22, aiming 5 m ahead along x at y 5.8 and z −8 with 55° vertical FOV. Settle for 24 frames before each pass. After warming both, run new, old, old, new and then the reverse.

Across 196 frames per version, mean frame time fell from 35.78 to 33.07 ms (27.95 to 30.23 FPS). The two groups went from 29.49 to 32.75 and 26.56 to 28.08 FPS. Mean scene draws fell from 524.9 to 514.7 while submitted primitives rose slightly from 92,330 to 92,747. This measures the frontage sweep only. Hardware and Windows performance remain unverified.

## Folded siding

[Before and after](../verification/aviation-siding.jpg) show the same shaded windows in both columns. The [Oregon aircraft hangar photograph](https://www.hangardirect.com/find-hangars/oregon) informed the blue lower band, pale upper panels and vertical folds. A new original mipmapped texture repeats 16 times on each wing and 37 times above the entrance for a consistent 1.12 m module. The walls retain their opaque collision and occlusion boxes.

Revised frontage score 60/100. Shape 65, detail 65, color 70, material 60, likeness 60, integration 70. The folds now read from the apron and the darker base distinguishes the doorway. Ribs use painted highlights and shadows, so their profile stays flat at grazing angles. The side elevation still has plain zinc walls.

Repeating the moving camera check above with only the siding switched gave 25.59 and 27.94 FPS for the original and revised versions. The second group's median frame time worsened from 34.67 to 35.62 ms despite faster average throughput. Scene draws averaged 512.9 and 514.7. Treat this as a visual improvement with inconclusive timing.
