# SandCat rear-door hardware · 20 December 2026

The early Swedish police SandCat in the [2009 Feber photo set](https://feber.se/bil/polisens-sandcat/153852/) has exposed rear-door hardware. The fictional Foord Sandcat now has two hinge barrels and a recessed pull latch on each rear door. Door geometry, hitbox, driver fit, lights and paint are unchanged. The photo is a visual reference, not a source of exact dimensions; the user-provided 2008 Autostrada page was inaccessible and is not claimed as inspected.

The editable source is `source_blender/sandcat.blend`; `tools/build_sandcat.py` generates `vehicles/sandcat.glb`. `tools/sandcat_rear_doors.bob` records the hardware layout and exported successfully with Bob 0.1.5. Blender 5.3.1 built the source and GLB; asset QA passed after correcting hinge contact. Astra 6.3 was unavailable locally. The GLB retains 26 mesh objects and 12 materials; triangles rise from 75,734 to 76,598 (+864).

![Rear doors with hardware](../verification/sandcat-rear-hardware-20261220.png)
![Rear doors before hardware](../verification/sandcat-rear-hardware-before-20261220.png)

## Isolated verification

An isolated copy imported with pinned Godot NG `a1e61e917` and passed `sandcat_model`, `sandcat_drive` and `sandcat_yard_exit`. The graphical close rear capture passed and was compared with the same baseline camera: 12,983 changed pixels, confined to the rear body and shadow region. Hinge boxes penetrate the wall by 22.5 mm; latch recesses penetrate by 7.5 mm, and pulls overlap their recesses. Blender QA and all three Godot scenarios were rerun after the contact adjustment. These are model/playability checks, not FPS or Windows evidence. The active 331-entry dirty worktree was not used for testing.
