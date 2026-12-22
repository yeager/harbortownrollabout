# DLSS quality modes and current SDK audit

The game already has native NGX DLSS Super Resolution in pinned Godot NG `26443087b`, with the official NVIDIA `310.9.16` runtime and license/provenance staged by the package pipeline. The pin and runtime files are unchanged. Previously the game always requested Quality at a two-thirds render ratio.

## Change

Graphics settings offer Quality (2/3), Balanced (0.58), Performance (1/2), Ultra Performance (1/3) and DLAA (1.0) on NVIDIA desktops with a compiled backend. Selection uses the stable `harbortown/dlss_quality` key. Unknown/malformed values retain Quality. The setting applies after restart; saving reloads preferences first and does not silently select DLSS.

The general 3D resolution control and adaptive resolution cannot override active DLSS quality. Existing resolution preferences remain stored and apply again after fallback or selecting another scaler. Forward+ Vulkan and the actual NGX hardware capability query remain mandatory. Unsupported hardware falls back while retaining the saved DLSS request and mode.

## Version scope

Official SDK revision `9981c6350dc58c0ce21f024fd65e31e851c31689` includes K/L/M preset definitions. NVIDIA documents DLSS 4.5 models M for Performance and L for Ultra Performance; recommended Quality/Balanced/DLAA use K. A render ratio alone does not prove which model a driver activates. This patch does not expose a fabricated version switch or force a preset through an unsupported engine API.

Sources checked 2026-12-22:

- [Official NVIDIA SDK](https://github.com/NVIDIA/DLSS/tree/9981c6350dc58c0ce21f024fd65e31e851c31689).
- [NVIDIA DLSS 4.5 FAQ and model mapping](https://www.nvidia.com/en-us/geforce/forums/geforce-graphics-cards/5/584406/nvidia-dlss-45-faq/).
- [NVIDIA DLSS 5 developer announcement](https://developer.nvidia.com/blog/whats-new-for-game-developers-dlss-5-with-3d-guided-neural-rendering-nvidia-ace-updates-and-new-rtx-kit-capabilities/).

DLSS 5 is a separate neural-rendering integration. Frame generation, ray reconstruction and DLSS 5 are not implemented by this SR backend. AMD Linux and native package runners do not establish RTX gameplay quality or performance.

## Verification

Pinned Godot NG with fresh absolute XDG profiles passes `graphics_dlss`: five ratios, legacy defaults, malformed saved modes, request preservation and unsupported-device fallback. A regression verifies an existing 75% resolution override cannot change active DLSS and returns after fallback. `settings_localization` checks actual option signals/save behavior and seven-language switching without resetting selection. All six catalogs pass gettext checks with 1,133 translated messages.

Retained local evidence: `/home/yeager/.cache/ht-dlss-quality-20261222/`. Rendered menu review and broader graphics regressions are recorded below after completion. No RTX FPS or DLSS 5 claim.

Final `graphics_quality`, `graphics_scaling` and `adaptive_scale_response` regressions pass. A separate Weston/pixman + llvmpipe compositor rendered the actual settings dialog in all seven languages at a 1120×820 root size. The NVIDIA-only row was deliberately shown for UI inspection on AMD, without enabling NGX. The first Finnish capture exposed clipped option text; minimum width now follows the translated font measurement. All seven final captures were inspected and the new row passes horizontal fit checks. Software UI rendering is not an RTX feature or FPS test.
