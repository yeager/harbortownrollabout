# Active settings dialog wrap check — AMD Linux

The full dirty active checkout was copied coherently into `/home/yeager/.cache/settings-wrap-active` without editing the active files. A narrower copy containing only `scripts/main.gd` was discarded because it lacked related dirty script signatures and could not parse; it is not evidence about the UI.

The full snapshot ran with pinned Godot NG build 2 and a fresh absolute XDG profile. At 1280 × 720, the Swedish Graphics settings page displayed the long DLSS compatibility note on three lines within the 735 px scroll content. The horizontal scroll position was zero, and no note or adjacent setting was clipped in the captured graphical frame. The run exited successfully. Local evidence: `~/.cache/settings-wrap-active/xdg/data/godot/app_userdata/Axels Utryckning/settings-wrap-1280.png` and `~/.cache/settings-wrap-active/large2.log`.

This checks the reported wrap at this resolution and locale. It does not cover every tab, translation, window size, or Windows layout. No UI change was needed.
