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

## Corrected sheet spacing

The earlier 1.12 m estimate treated the entire texture as one face. The imported wall actually uses U from 2/3 to 1 and V from 0 to 1/2. Four painted ribs repeated 16 times across that atlas put them about 838 mm apart on each 17.87 m wing. Only the upper half of the texture appeared, cutting off the bottom flashing.

The [Ruukki T20-79 section](https://www.ruukki.com/docs/default-source/roofing-documents/estonia/trapezoid-t20_t20-79w-1100-%28pp20a%29.pdf#page=1) and [facade profile](https://www.ruukki.com/building-envelopes/products/facade-claddings/low-profile-sheets/facade-cladding-detail---low-profile-sheets/low-profile-t20-79-1100) inform the new 1,100 mm repeat with eight ribs. A darker lap marks each sheet. The recess and slopes use the drawing’s 24 mm trough and 58.5 mm opening. The replacement 256 × 256 mipmapped texture uses the same texel count as the original 128 × 512. The wings share a standard material and the fascia uses its own width. A trial shader with dynamic normal variation increased close-up Forward+ GPU time from 17.80 to 18.75 ms, so the final treatment keeps painted slopes.

The aviation museum scenario counts the eight ribs in the imported texture, measures the outward face UV extent on all three boxes, checks 137.5 mm pitch within 0.1 mm and verifies one full texture height. All ten aircraft and the walkable route passed with 2.38 m clearance west of the DC-3 and at least 6.05 m below suspended aircraft.

### Moving camera comparison

Use Godot NG 26443087b on Linux with integrated AMD Radeon graphics. Freeze the daylight scene with seed 74, 960 × 760 output, 55° vertical FOV, 95 m far plane, fixed 60 Hz simulation, occlusion enabled and vsync off. Switch only the three materials between the original at 238269b4 and the revised version. Look at museum offsets (0,4,−9), (−12,2,−9) and (−10,2,−9), respectively. After 24 settling frames per block, sample 48 moving frames, shifting along X in 8 cm increments to 32 cm and back. Discard a warm-up pair and compare median block means over ABBA BAAB BAAB ABBA. A is original, B revised. Values are wall time and GPU time in milliseconds per frame.

| View | Renderer | Wall ms A → B | GPU ms A → B | Draws per frame A → B |
| --- | --- | ---: | ---: | ---: |
| Front (0,4,−33) | Forward+ | 15.17 → 15.90 | 13.20 → 12.94 | 450.58 → 450.58 |
| Oblique (−19,2,−14) | Forward+ | 20.89 → 18.51 | 15.95 → 14.35 | 709.98 → 709.98 |
| Close (−9,2,−11) | Forward+ | 19.26 → 18.79 | 16.32 → 16.08 | 348.42 → 348.42 |
| Front (0,4,−33) | Compatibility | 8.78 → 10.20 | 7.60 → 8.17 | 480.58 → 480.58 |
| Oblique (−19,2,−14) | Compatibility | 12.29 → 11.83 | 9.76 → 9.53 | 841.52 → 841.52 |
| Close (−9,2,−11) | Compatibility | 11.05 → 10.74 | 9.48 → 9.45 | 391.04 → 391.04 |

The oblique view ran faster in both renderers. The front view took longer, particularly in Compatibility. A reverse-order Compatibility replay with the jet fittings in place gave 10.66 → 10.91 ms wall time and 8.01 → 7.99 ms GPU time. Draws stayed level. The results do not establish an overall speedup.

[Forward+ comparison](../verification/aviation-sheet-spacing.jpg) shows original, revised and amplified absolute differences. Rows cover the entrance, oblique approach, close wing, far corner, night doorway, west wall, rear and east wall at night.

Square to the wing at 4.11 m, the central 840 pixels give a dominant repeat of 139 mm in both renderers using a Hann-windowed Fourier spectrum. At 25 m, shift the camera sideways by half a projected pixel and compare the central 230 × 40 pixels against a linear half-pixel translation. Mean absolute RGB error on the 0–255 scale for original, high-contrast trial and final was 0.56, 1.64 and 0.52 in Forward+ and 0.64, 1.90 and 0.67 in Compatibility. This measures a single movement under fixed lighting.

Revised frontage estimate 62/100. Shape 65, detail 68, colour 70, material 62, likeness 65, integration 70. Sheet spacing and the lower flashing now match the intended scale. The surface still lacks real relief and the side and rear elevations remain plain.
