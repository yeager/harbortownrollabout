# Dax picnic tables and parasols · 19 December 2026

The [Rasta picnic table](https://www.runelandhs.se/kontorsinredning/utem%C3%B6bler/picknickbord-b%C3%A4nkbord/picknickbord-rasta) and [product photograph](https://cdn.runelandhs.se/content/images/thumbs/0133470_picknickbord-rasta-lxbxh-1500x1850x780-mm-brungalvaniserad_400.jpeg) informed the curved tube supports and paired timber backrests. The game version is narrower to fit the existing outdoor collision box. The [Swift Shades café parasol](https://www.swiftshades.com/product/180cm-cafe-parasol/) shows [striped fabric and a hanging valance](https://www.swiftshades.com/wp-content/uploads/2025/04/180cm-Cafe-Parasol-2.jpg). Dax uses terracotta and cream colours and a 2.19 m shade diameter.

The four indoor and three outdoor sets share the same bench and table mesh. The 36 mm pole passes between the two inner boards through a 44 mm opening. Only the terrace sets have a parasol. Setting their height from the pavement surface closes the old 33 mm gap under the bench bases. Collision bounds and pavement geometry are unchanged.

## Checks

Rebuild with `blender -b --factory-startup -P tools/build_dax_picnic.py`. A contact check on the first frame found two independent halves. Two cross braces now join the halves beneath the tabletop. A second check confirmed that all 22 table parts form one assembly and the four parts of the removable parasol form another. Blender 5.3.1 game QA passed with no source warnings. GLB reimport reports 1,928 and 1,352 duplicate vertices at split seams, no loose vertices and zero UV overlap. Four random-colour and wireframe views were inspected.

Each table has 1,480 triangles and each parasol has 1,148. The new seating uses ten mesh instances in place of 48, with more triangles at close range. No frame-rate change was measured.

Godot NG a1e61e917 on X11 checked all seven floor contacts, shared meshes, three outdoor shades and the table footprints. The terrace was inspected by day and night, and the dining room from inside. The headless drive-through scenario covers contact and fit, ordering, pickup and route clearance with gamepad and tablet controls.

![Slatted benches and striped parasols on the Dax terrace](../verification/dax-picnic-20261219.png)
