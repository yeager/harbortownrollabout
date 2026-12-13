# Fire engine fixed shutter seams — 2026-12-14

The fire engine GLB has many individual narrow shutter seams. The locker script first reshapes each bay; then `FireLocker._batch_shutter_seams` combines only the fixed seams that share the same active material. Original nodes retain their names and transforms for inspection, but no longer render. The openable shutter's seams remain independent because the locker hides them one at a time as they pass the roof edge.

Verification on the pinned Godot-ng 4.8 engine:

- `tests/fire_engine_locker.gd` passed and counted 69 grouped fixed seams; it opened and closed the shutter, restored fittings, and checked work lights.
- `tools/fire_shutter_profile.gd` rendered the separate and batched versions with the same camera and light in the OpenGL Compatibility renderer. At 1280×800, the PNGs were pixel-identical (zero different pixels). Isolated draw calls changed from 703 to 635.
- `tests/fire_engine_bmw_contact.gd` passed: the fire engine stopped before both parked BMWs at 16 m/s and toppled the existing street lamp at 6 m/s.

The draw-call result applies to this isolated view only. It does not establish a city frame-rate gain or resolve the reported RTX 4060 Windows lag.
