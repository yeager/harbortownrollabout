# Rendering and material standard

The scope includes existing and future vehicles, buildings, characters, vegetation and props. Improve the whole scene consistently while preserving gameplay, localization, visibility and real-time performance. This is a target and acceptance guide, not a declaration that all assets already meet it.

## Materials and assets

Use reference-based physically based materials. Distinguish coated paint, exposed metal, glass, rubber, fabric, skin, masonry and wood. A painted metal panel has a dielectric coating; do not classify it as exposed brushed metal from its name alone. Use normal and roughness maps where the real surface calls for spatial detail, with correct color space, UV scale, tangents and mipmaps. Do not invent visible noise for smooth finishes. Share textures/materials and pack compatible maps where supported. Keep geometry, collision, boarding, seating and animation contracts intact.

Audit each existing asset against the same standard. Record references, actual runtime material coverage, remaining defects, mesh/surface counts, texture memory and representative near/gameplay/distant views. Validate both editable source and delivered geometry. No universal quality score follows merely from adding maps or effects.

## Lighting and image pipeline

Use HDR environment lighting and physically based reflection response, with consistent daylight, night and weather behavior. Check contact shadows, atmospheric depth, cinematic tone mapping and restrained bloom in representative city views. Temporal anti-aliasing must respect temporal upscalers and renderer capabilities. Velocity-based motion blur requires real motion vectors, correct disocclusion and camera-cut handling, UI exclusion and a user control; camera-only smearing is not equivalent.

Screen-space reflections and ambient occlusion are approximations with missing off-screen information. Do not describe them as fully physically accurate reflections or lighting. Choose suitable environment/probe support where required, with bounded update cost. Keep labels and child-facing controls readable, and provide renderer-compatible fallbacks.

## Acceptance

Compare before/after using the pinned engine, matching scene, camera, time, weather, traffic, resolution and graphics settings. Review dry/wet and day/night views plus moving gameplay for ghosting, shimmer, clipping and loss of visibility. Measure frame-time distributions, startup stalls, draw counts and memory on the actual supported renderer. Linux results do not establish Windows or macOS performance. Enable costly effects by default only after measured visual and performance acceptance. Preserve manual quality controls and existing profiles.

## Starting point

The game already has an EXR-driven reflection sky with weather/day-night handling (`environment/daylight.gdshader`), filmic tone mapping and subtle glow (`scripts/main.gd`). `scripts/graphics_quality.gd` exposes capability-gated TAA, SSAO, SSR and SSIL, and `scripts/graphics_hdr.gd` handles HDR tone-mapping compatibility. These existing paths must be audited and extended rather than duplicated. Diffuse ambient lighting currently uses a color source. Complete scene-wide PBR coverage, atmospheric-depth acceptance and velocity-based motion blur remain open.
