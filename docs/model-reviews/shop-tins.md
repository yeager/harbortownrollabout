# Shop street display tins

[Matched views](../verification/shop-tins.jpg) show the café, kiosk, grocery and a close crop below. Previous equipment is on the left. The [round tinplate package](https://www.luckytinbox.com/New-Design-Custom-Tinplate-Container-Empty-Food-Grade-Metal-Cans-Tea-Packaging-Cylinder-Box-for-Tea-pd588898648.html) informed the cylindrical profile and overhanging metal cap. The colors follow the existing game palette.

The former boxes intersected the shelves by 5 mm. Forty-eight painted bodies now start on the shelf tops and meet separate tapered lids. All six shelves reach the rear walls across the previous 35 mm gap. The grocery checkout lettering sits above the top row.

Shape 70, detail 55, color 65, material 60, reference likeness 60 and in-game fit 75. The minimum is 55. The tins still lack individual labels and rolled seams. Repeated colors and even spacing make the stock look uniform.

Two MultiMeshes per store preserve separate shop culling. Godot NG 26443087b on Linux llvmpipe at 960 × 760 compared four ten-frame blocks per variant at each camera after six settling frames per switch. Draw calls dropped from 205 to 170, 127 to 92, 122 to 87 and 60 to 50. Mean frame times in ms changed from 33.89 to 29.81, 53.93 to 54.32, 40.02 to 41.76 and 42.44 to 42.94. No consistent FPS gain.

The graphical kiosk and shopper test checked 48 base heights and lid contacts, purchases, meals, checkpoint resume and re-entry. Headless also passed gameplay and counts. Its dummy renderer returns identity transforms, so geometry checks run graphically.

## Printed wraps

[Plain and printed versions at the same four cameras](../verification/shop-tin-print.jpg). The visual reference was [Theory of Tea packaging by Saya Tuleutayeva](https://toleutai.com/theory-of-tea-brand-identity-packaging). Original bean, leaf and apple illustrations share one mipmapped 768 × 272 wrap. Each store shifts the print around the cylinder to face the relevant illustration forward. The shelf colors remain visible under the ink.

Detail rises from 55 to 65 for the illustrations, borders and dotted trim. Material and likeness still limit the score to 60. The stock repeats exactly across shelves, the lids lack rolled seams and the print lacks paper grain.

Godot NG 26443087b on Linux llvmpipe rendered the existing batches with and without the texture in alternating blocks of ten frames, four blocks per state per camera. Draw counts remained 170, 92, 87 and 50. Mean frame times in ms changed from 29.82 to 28.76, 54.95 to 55.12, 39.65 to 48.01 and 52.57 to 45.11. The wide grocery view was slower and the close view faster. No consistent timing benefit.

## Rolled rims and pressed lids

The [slip-cover tin photographs](https://www.thecarycompany.com/media/pdf/specs/30W02X.pdf) informed the raised edge, lower bead and pressed lid. The illustration scale and colours remain specific to the game. [Six paired views](../verification/shop-tin-rims.jpg) show the original on the left and the new profile on the right. The upper shelf shifts the palette by three places so the same colours no longer repeat directly above each other.

Bob 1.3.1 validated the 16-sided solid of revolution. The runtime mesh matches all 14 radius and height pairs. It splits the paper boundaries for separate normals and texture coordinates and omits the underside against the shelf. The pressed centre sits 5 mm below the lip. The shared mesh has 430 triangles up close, then 174 and 86 at lower detail. Each shop uses one MultiMesh for both rows. A single shader distinguishes rough printed paper from reflective tinplate.

Provisional scores are shape 75, detail 70, colour 70, material 65, likeness 65 and integration 75. Overall 65/100. The paper still lacks grain, the lid lacks fine brushing and all containers have identical proportions.

### Paired shelf views

Linux Radeon Compatibility, Godot NG 26443087b at 960 × 760, 52° vertical field of view, simulation paused. Compare b6d0d5fe with the new stock in the same scene. Alternate ABBA BAAB, then invert the order in a fresh launch. Allow six settling frames per switch and measure 18 frames. Median block means below include the room. Frame time varied even though draw calls fell in all six views.

| View | Draws before → after | First order ms | Reverse order ms |
| --- | --- | --- | --- |
| Café close | 63 → 61 | 6.820 → 6.734 | 6.601 → 6.743 |
| Kiosk close | 73 → 71 | 6.279 → 6.353 | 6.026 → 6.188 |
| Grocery close | 35 → 33 | 7.970 → 7.915 | 7.569 → 7.556 |
| Café shelves | 49 → 46 | 6.439 → 6.563 | 6.332 → 6.331 |
| Kiosk shelves | 58 → 56 | 6.769 → 6.734 | 6.473 → 6.445 |
| Grocery shelves | 69 → 67 | 8.059 → 7.881 | 7.635 → 7.493 |

The kiosk and shopper scenario passed headless on Linux builds 26443087b and 84f437b4b. Two graphical attempts stopped under memory pressure and were discarded. A fresh Radeon run on 26443087b with fitted vehicles passed shelf checks, purchases, eating, checkpoint recovery and parked trike re-entry. The pinned headless run also passed after updating to 0d13439b.
