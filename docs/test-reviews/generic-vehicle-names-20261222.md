# Generic vehicle descriptions — 2026-12-22

Road-vehicle cards, entry actions and mission receipt subjects use generic vehicle types instead of manufacturer or model names. Individual ferry names are preserved; see the [named-vessel follow-up](ferry-vessel-labels-20261222.md). The display registry is independent of resource paths, fleet indices and checkpoint identities. The 77 road entries and three extra entries keep their existing order and source assets. Workplace entry identities remain unchanged.

Existing saved favourites and receipt subjects are converted through explicit compatibility aliases. Duplicate old/new favourites collapse to one entry; unknown nonempty future names remain intact. Conversion happens before receipt-subject validation. New receipt subjects use the same conversion. Internal asset/node names, historical references and compatibility aliases intentionally retain their old strings.

## Local verification

Pinned Godot NG build2, fresh absolute XDG profiles, Linux headless scenarios: generic_vehicle_names, generic_vehicle_profile (real settings round trip, separate profiles, legacy favourites and receipt subjects), checkpoint_vehicle_ids, vehicle_gallery_drive (all 77 road vehicles and three extra activities), workplace_selection, aviation_museum, bus_route, harly, classic_moped, hooklift_drive, sandcat_drive, harvest_delivery, vehicle_localization, profile_resume, mission_resume (all 27 steps across nine vehicle types), settings_localization, ferry_vessel_labels and ferry_passenger pass. The gallery regression retains the classic fastback and sports sedan indicator/reverse checks by stable ID rather than obsolete display text. All seven languages are covered; the six translated catalogs pass the localization checker (1,212 messages each), alongside the English source template.

Named sister-ferry actions use localized templates with the proper Lotten/Lisen identity. Named-landing quest receipts, recorded-audio lookup keys, story dialogue and internal ferry identifiers remain unchanged. The separate [vessel-label review](ferry-vessel-labels-20261222.md) records current verification. The original generic ferry wording has been superseded.

## Gallery readability and saved-profile review

An independent isolated X11/llvmpipe review measured 602 category-visible card observations across all seven languages. The original single-line captions clipped 52 observations. Native word wrapping removes that overflow without changing the 166 × 94 card size, seven columns or 14-point font. Captions use one or two lines. Two-line captions leave a 92 × 46 image area, compared with 132 × 66 for a one-line caption. The shorter German road-marking description avoids an awkward compound-word split.

A genuine saved vehicle-30 profile restores 50 old receipt labels, deduplicates favourites to the same three physical vehicles and preserves stable selection identity. The committed settings round-trip regression additionally covers shared and separate profiles. A second visual review covered German/Finnish wrapped work menus and the Spanish favourites menu; the actual German catalog now renders Fahrbahnmarkierer at 133 pixels within 158 available. Bus front/rear descriptions were also rendered in English, Spanish and Finnish: all six glyph bounds fit the authored 0.42 m/0.48 m badge widths. A second review covered the Spanish front and Finnish rear close-ups.

## Remaining model work

Visible manufacturer/model wordmarks in mesh assets and existing preview images require a separate asset change. Several historical sources fail the mandatory full-mesh Blender QA gate; their edits are held for correction. The text change does not approve those unfinished models, claim that every visible badge has been removed, or establish a high model-quality score. No performance claim follows from naming tests.

Representative actual game views: [German work vehicles](generic-vehicle-names-20261222/gallery-de.png) and [Swedish cars](generic-vehicle-names-20261222/gallery-sv.png). These screenshots document text/layout acceptance; the remaining mesh wordmarks described above are not approved by them.
