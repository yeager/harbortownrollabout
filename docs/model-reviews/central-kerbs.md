# Central zebra approaches

The [Stockholm kerb reference](https://www.funka.com/projekt/myter-om-tillganglighet/finns-det-losningar/finns-det-losningar-som-passar-alla-manniskor--oavsett-funktionsformaga/) shows a lowered section for passage beside a raised edge. The game has level asphalt and paving at these crossings. The original separate kerb continued across each landing, 11 cm above both surfaces.

[Crossing comparison](../verification/central-kerbs.jpg) shows the original at left and the revised layout at right. The close views use the same seeded drive at step 900 and two poses. The lower row shows the opposite approach and the two boulevard crossings. A tree obscured the fourth overhead angle.

At the south crossing all four ankle centres were at 0.03 m. All four ground queries returned −0.02 m. Raising the rear feet would leave the separate kerb intersecting other walkers. The revised layout uses the edge paint spans for the kerb mesh and its collision boxes. The two boulevard crossings at x = ±12 and two side street crossings at z = ±6.35 each have two clear approaches. No changes to walking speed, animation, signal timing or route choice.

The initial score was **55/100**. Shape 65, detail 55, color 65, material 55, reference likeness 60 and integration 70. The raised ends still have square profiles and uniform color. The landing lacks tactile paving and stone joints.

Godot NG 26443087b on AMD Linux passed city_perimeter headless and in Compatibility with llvmpipe. Physics rays cleared 24 approach samples and hit eight adjacent raised sections. The graphical run matched all twelve runtime box instances to collision bounds and verified 1,215 zebra paint samples. The capture-only scene disabled physics and was unsuitable for collision testing. No frame-rate change was measured.

## Granite finish

The [Beer Sten granite edging photograph](https://www.beersten.no/produktkategorier/kantstein) shows grey blocks with a speckled finish and narrow transverse joints. Each existing span now fits a whole number of stones close to 1.1 m long. This is an art scale estimate. Grain fades with pixel footprint and the seams continue down the vertical faces. Rain darkens the finish and snow settles on top.

[Four paired views](../verification/kerb-stone.jpg) show the former surface at left. The right column uses dry stone on both axes, then isolated wet and snow inputs on the kerb only. The surroundings remain dry for comparison. Godot NG 26443087b passed the graphical city perimeter test. All 16 adjacent pairs matched draw and primitive counts within each pair. The third camera had more visible geometry after the first pair. Under concurrent CPU load median llvmpipe frame time rose from 203 to 214 ms, with 10 of 16 pairs slower. A performance cost remains possible. Repeat on a quiet machine before extending this treatment elsewhere.

Current provisional score **60/100**. Shape 65, detail 60, color 70, material 65, reference likeness 60 and integration 70. Block joints and grain address the uniform strip. Square ends, the missing bevel and lack of tactile paving still limit fidelity.
