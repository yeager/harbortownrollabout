# Harbor Town hospital

[Day and night city comparison](../verification/hospital-ward.jpg). Each row shows the old and new hospital by day, then the same pair at night. Rows show the main facade, pedestrian entrance, ambulance intake, west wall, rear, east wall and helipad. This is the procedural [hospital](../../environment/hospital.gd). The unused imported shell does not receive this rating.

[Region Stockholm’s Södersjukhuset overview, page 26](https://www.regionstockholm.se/496bda/contentassets/f9068bd8b0be4a3bb78020d0f034d1c2/region-stockholm-green-bond-impact-report-2024.pdf#page=26) describes separate emergency, care, treatment and service functions. The game compresses those functions into one small ward with an intake and public entrance. The comparison is functional. The [hospital's entrance and rear photographs](https://www.sodersjukhuset.se/for-vardgivare-och-myndigheter/nationell-hogspecialiserad-vard/) could not be verified at full resolution, so exact facade likeness remains open.

| Axis | Score | Evidence |
| --- | ---: | --- |
| Shape | 65 | Recognizable projecting intake and rooftop pad, simple rectangular ward. |
| Detail | 65 | Rails, shutter, tactile path, split panes and blinds. Sparse side walls. |
| Color | 65 | Cream masonry contrasts with blue glazing and warm rooms. |
| Material | 55 | Daylight gradient and shaded edges give depth. The glazing lacks actual reflected scenery and the wall panels have little relief. |
| Design fidelity | 50 | Distinct visitor and emergency approaches, limited campus and service differentiation. |
| In-game fit | 70 | The ambulance can enter the lit intake. The ward stays sealed and the medical helicopter has a dedicated pad. |

Provisional **50/100**. Winter and the full pedestrian perimeter still need review.

## Ward glazing

The former 204 box panes and 204 opaque backings plus 30 blinds and 30 rails used 5,616 triangles. One opaque batch of 204 quads now uses 408. The 34 illuminated panes use the day cycle. Per-pane data preserves the previous blind pattern. The shader approximates the blinds on the glass plane, so they lose physical parallax at grazing angles. The entrance glass and intake remain separate.

Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers at 960 × 760. One paused city launch per version, three settling and ten timed frames per viewpoint. Mean frame time over seven daylight views went from 43.52 to 41.56 ms and night from 43.25 to 41.20 ms. Draw counts fell by 5–11 in all 14 views. A few timings were flat or slower. These single-run means do not establish citywide or hardware GPU performance.

The graphical hospital handoff test verified the four outward elevations, 204 panes, 34 lit panes and 30 blinds. The ambulance handoff and doctor route passed, as did the headless helicopter, occlusion and seven-locale sign tests.
