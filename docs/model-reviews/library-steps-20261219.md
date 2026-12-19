# Library side entrance · 19 December 2026

[The Stockholm entrance by Lundgrens Smide](https://www.lundgrenab.se/2018/11/20/handgjort-smidesracke/) shows a [sloping black handrail with a rolled end and square feet](https://www.lundgrenab.se/wp-content/uploads/2018/11/Smidesr%C3%A4cke-framsida-e1542707699412-350x253.jpg). The game version has matching rails on both sides, with six narrow balusters per side. The four granite treads have rounded leading edges and paired grooves. A raised sill closes the gap below the oak doors.

At scene construction the library uses the imported stair bounds to position the new flight. The original stair mesh is replaced in place and the existing granite shader still finishes the stone. The ironwork adds one mesh instance per building. All seven copies share its mesh. The 1.144 × 1.88 m footprint and four 170 mm rises remain. No collision or door interaction was added.

## Checks

Rebuild with `blender -b --factory-startup -P tools/build_library_steps.py`. Blender 5.3.1 found a zero-area UV face on the first flight. Unwrapping the profile before triangulation fixed it. Game QA passed with no source warnings, 252 stone triangles and 544 iron triangles. The GLB reimport reports 196 and 482 duplicate vertices respectively at UV and shading seams. Neither mesh has loose vertices. Four random-colour and wireframe views were inspected. A separate intersection check found a connected path to the granite for all 26 closed components.

Godot NG 4.8 a1e61e917 passed the building occlusion test in an isolated project. The graphical X11 run checked the stair bounds, granite shader, shared railing mesh and railing clearance inside the footprint of all seven libraries. Both close and street views were inspected. These are geometry checks. No change to frame rate was measured.

![Steps and ironwork at the library side door](../verification/library-steps-20261219.png)
