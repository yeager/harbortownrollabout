# Matched current-source Linux engine build on AMD

Godot NG source `e3d2808d90a3a74b4b2d981f77aafb1db413e19c` was clean on the local AMD workstation. The editor, Linux release template and Linux debug template were rebuilt here with Vulkan and the locally verified NVIDIA NGX SDK, `accesskit=no`, `debug_symbols=no`, `lto=none` and `disable_path_overrides=no`. All three report `4.8.stable.custom_build.e3d2808d9`. Their SHA-256 digests are:

| Target | SHA-256 |
| --- | --- |
| Editor | `6c47537da838a5b90192ffe4cef111ae1d23f9dbea2b84052a931316ee82c033` |
| Linux release template | `a9941e071cff9d5bb9df80ee201b48574f415574db65c924c522996be207a2d4` |
| Linux debug template | `cabe098e89d8047c574fcd5ca3f442406610cf72900b4c4cb584afd5f19cb7ff` |

A clean `git archive` of pushed game main `76e3682d` was imported by that editor. `weather_transition.gd` passed headlessly in a fresh user-data profile. The graphical `render_thread_atlas.gd` test then passed with X11/OpenGL Compatibility on the editor and both templates in safe and separate rendering modes. Safe runs drew 300 frames each; separate runs drew 466, 462 and 466 frames respectively. No crash, runtime error or lost-context line appeared. Each separate run retained Godot's explicit experimental-feature warning.

This verifies a matched Linux build and the atlas stress case on this AMD machine. It does not validate continuous rain parity, Windows/macOS templates or native platform performance, and does not justify changing the game's pinned `a1e61e917` engine or enabling separate rendering by default. Local logs and archive: `~/.cache/harbortown-engine-e3d2808d90-{editor,template_release,template_debug}-build.log` and `~/.cache/harbortown-engine-e3d2808d90-validation/`.
