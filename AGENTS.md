# Harbor Town Rollabout

Read [PROJECTMEMORY.md](PROJECTMEMORY.md) for past decisions and [the work list](docs/Arbetslista.md) for outstanding tasks. Check current code before relying on a historical note. Update the work list when an item is verified.

## Working on the game

Independently search online for visual references whenever modeling or revising any game asset. This applies to vehicles, buildings, characters, props and procedurally generated objects, including when the user supplies reference images. Use the images for inspiration and record the source links with the model's review notes.

Use the pinned Godot NG fork based on Godot 4.8 stable from `yeager/godot-ng` (`godot-ng` on the local Linux workstation; `godot-4.8` is a compatibility command). Install the matched editor and desktop templates with `python3 tools/install_godot_engine.py`; the exact revision and checksums are in `tools/godot_engine.json`. Keep engine work in the yeager fork and do not open PRs against official Godot. Open `project.godot` and press F5 to play. Keep player-facing instructions in [README.md](README.md). The public executable and app name is `harbortown`.

Mesh QA must cover delivered runtime geometry. When editable sources and exported geometry differ, import and check the actual exported asset as well as the source.

Use generic vehicle type descriptions for all public vehicle names, such as Police SUV or Light truck. Do not add manufacturer or model names to menus, vehicle badges or mission subjects. Preserve stable resource/save IDs, registration numbers and service markings. Individual vessel names, including Lotten and Lisen, remain proper names; they are not manufacturer names. Keep original names only in compatibility aliases, internal resource identifiers and reference/credit documentation.

Use the existing language catalogs for player-facing text. Follow [the localization guide](l10n/README.md) and run `sh tools/check_localizations.sh` after changing translations.

To verify a change, run the relevant scenario from the project root, for example `godot-4.8 --headless --script res://tests/weather_transition.gd`. Set `XDG_DATA_HOME`, `XDG_CONFIG_HOME`, and `XDG_CACHE_HOME` to fresh, absolute paths under the local cache; Godot may ignore relative paths and write to the player's normal profile. Check visual changes in the running game.

## Before publishing

Review the staged diff and file list. Run `gitleaks protect --staged --redact` before committing. Before pushing, scan the outgoing history with `gitleaks detect --redact` and inspect the files included in any release archive. Keep credentials, private keys, tokens, passwords, signing identities, private configuration and original family photos out of Git, packages, issue reports, logs and external services. Use the approved game artwork for public images.

If a scan finds a possible secret, stop publication and investigate locally. Report its location with the value redacted. If a real credential was already exposed, notify the owner so it can be revoked or rotated.
