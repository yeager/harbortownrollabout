# Dax terrace tray return · 20 December 2026

Dax already has ordering, pickup and terrace tables. This addition places a compact, unbranded tray-return cabinet beside the terrace wall at local (6.72, 0.21, −7.43). It has three sorting openings, colored markers and a ledge with returned trays. It is decorative; it adds no mission interaction.

[UFC Que Choisir's fast-food survey, page 12](https://lavienne.quechoisirensemble.fr/wp-content/uploads/sites/92/2024/01/Le-z%C3%A9ro-d%C3%A9chet-en-fast-foods-et-caf%C3%A9s.pdf#page=12) documents separate in-room collection for used tableware, liquids and packaging. The fictional cabinet uses that functional pattern; no brand sign or layout was copied. Bob 0.1.5 source in `tools/dax_tray_return.bob` records the cabinet, ledge and tray layout. Blender 5.3.1 imported its GLB. Production geometry is procedural Godot boxes. Astra 6.3 was unavailable locally.

![Dax tray return by day](../verification/dax-tray-return-day.png)
![Dax tray return at night](../verification/dax-tray-return-night.png)

## Isolated verification

An isolated archive of committed main `7620f4b7` imported with pinned Godot NG `a1e61e917` under fresh absolute XDG paths. `tests/dax_drive_through.gd` passed the drive route, clearance, lighting, ordering and pickup checks. The new obstacle spans local x=6.15–7.29, z=−7.72…−7.14; the nearest existing table obstacle spans x=4.2–5.8, z=−10.425…−8.775 and the entrance is centered at x=1, z=−6.5. AMD OpenGL day/night captures were reviewed. These are geometry and gameplay checks, not FPS or Windows evidence. The active 331-entry dirty worktree was not used for testing.
