# Boule court measuring reel — AMD review

Reference images: [CEP umpiring guide, page 20](https://www.cep-petanque.com/umpiring/UmpiringGuide-Ver1-3.pdf#page=20) shows a yellow manually wound circular tape reel with a dark hub/handle; [ActiveSG equipment guide](https://www.activesgcircle.gov.sg/learn/petanque/equipment-for-petanque) describes measuring tape use when two boules are close. The game model is an original unbranded interpretation.

Bob `source_blender/boule_tape/tape.pipe` builds the handle, grip and rest; Blender `source_blender/boule_tape/finish.py` adds the circular flanges, hub and tape tip. Final `environment/boule_tape.glb` has 572 triangles and six surfaces. One static decorative instance should sit on the boule bench at `Vector3(98.2, 0.265, 68.5)`, without collision or interaction. It does not imply a measuring mission.

Pinned Godot NG `a1e61e917` imported the isolated GLB with fresh absolute XDG paths. Graphical day and night capture `TAPE_QA_OK`, exit 0. Images `tape-day.png` and `tape-night.png` show the reel on the bench, clear of the court and sidewalk. First graphical fixture was rejected because Pause overlay obscured the model; the accepted run resumed before capture. No FPS/Windows claim. Active game/engine files unchanged.

To rebuild locally, run `bob eval --scene --out tape.glb tape.pipe` in `source_blender/boule_tape/`, then `/snap/blender/current/blender -b --python finish.py` there and copy the resulting `boule_tape.glb` to `environment/`. The intermediate Bob GLB and editable Blender file are included. Astra 6.3 was not available in the local tool inventory, so Bob and Blender 5.3.1 were used.
