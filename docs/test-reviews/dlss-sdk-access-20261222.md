# Official DLSS 4.5 and 5 integration audit

The owner explicitly requests both DLSS 4.5 Super Resolution and DLSS 5 neural rendering. The existing quality selector alone is not completion of either hardware acceptance or the separate DLSS 5 integration.

## DLSS 4.5 candidate

The pinned NVIDIA SDK `9981c6350dc58c0ce21f024fd65e31e851c31689` is version 310.9.16 and includes presets K=11, L=12 and M=13. Its defaults use M for Performance and L for Ultra Performance. A new isolated engine candidate based on pinned source `26443087b` explicitly configures M for Quality/Balanced/Performance/DLAA and L for Ultra Performance when the new restart-only model preference selects DLSS 4.5. NVIDIA-recommended default leaves all hints untouched; a DLSS 4 selection uses K.

The helper compiled against official SDK declarations and passed a parameter-recorder check for all five mode keys, automatic/invalid values and exact K/L/M values. A full local SDK-enabled editor build passes, as does a fresh headless probe for the registered preference and compiled NGX backend. The candidate reports `4.8.stable.custom_build.26443087b`; it is not the installed matched Harbortown engine. No pin change, Windows build or actual RTX evaluation is claimed. The isolated game model selector also passes persistence, malformed-value handling and seven-language widget tests with both the installed engine (capability false) and candidate engine (capability true). All seven software-rendered selector views fit and were inspected. Native matched templates and actual RTX quality/frame-time acceptance remain pending. Actual AMD OpenGL/Vulkan probes pass three fallback/restoration sizes; the Vulkan probe also passes motion decoding at an odd 13×9 extent without altering its source vectors. These are non-RTX fallback checks, not DLSS activation.

The game candidate is `/home/yeager/.cache/ht-dlss45-game-cd991620/`; its six catalogs pass with 1,137 translations. Candidate/evidence remain local under `/home/yeager/.cache/ht-dlss45-engine-26443087/` and `/home/yeager/.cache/ht-dlss-official-audit-20261222/`.

## DLSS 5 access

On 2026-12-22, NVIDIA's latest public Streamline release is v2.14.16 (published 2026-10-16). The downloaded official x64 archive has 276,016,170 bytes, SHA-256 `32041e51db0cab709a271b72a352281b690c2abbd669a827809401a5dd23956b`, and 511 entries. Its complete inventory contains no `sl.dlss_nr` plugin, `sl_dlss_nr.h`, neural-rendering guide or `nvngx_dlssnr` runtime. It includes SR, RR and FG components. The checked public Streamline source tree `625db07d4bca5abc67d781c42af7e7fb0761f1b6` likewise has no NR API/header path.

Official RTX Remix source `a437ee8c763e95442150ef28d39077a7bd6b866a` now contains neural-rendering implementation code, but its wrapper includes NR-specific NGX headers absent from its public DLSS submodule revision `374959484e79a640feaba44c93ac8cfb0a03f5b5` and from current public SDK main. Public renderer source is useful context, not a complete SDK/resource/redistribution contract for this game.

NVIDIA staff state on November 9 that the DLSS 5 SDK is not publicly available and current integrations involve developer partners. Authorized SDK/API access remains the concrete missing dependency. Do not invent NGX feature IDs, copy models from other products, or label an SR setting as DLSS 5. This blocks the NR integration component, not continued game development.

Sources:

- [Official Streamline v2.14.16 package](https://github.com/NVIDIA-RTX/Streamline/releases/tag/v2.14.16).
- [Official DLSS SDK](https://github.com/NVIDIA/DLSS/tree/9981c6350dc58c0ce21f024fd65e31e851c31689).
- [NVIDIA DLSS 4.5 model mapping](https://www.nvidia.com/en-us/geforce/forums/geforce-graphics-cards/5/584406/nvidia-dlss-45-faq/).
- [NVIDIA staff SDK-access statement](https://forums.developer.nvidia.com/t/official-dlss-5-neural-rendering-plugin-access-for-unreal-engine-5-8-2/382731/11).
- [Official RTX Remix neural-rendering source](https://github.com/NVIDIAGameWorks/dxvk-remix/blob/a437ee8c763e95442150ef28d39077a7bd6b866a/src/dxvk/rtx_render/rtx_dlss_neural_rendering.cpp).

## WanGP worker review

The [WanGP installation guide](https://github.com/deepbeepmeep/WanGP/blob/main/docs/DLSS5.md) describes separate media workflows. Neural Rendering uses a Windows 11 worker with GeForce RTX hardware, including when Python runs under WSL. Native Linux support in the guide concerns experimental 2× video frame generation on compatible NVIDIA Vulkan systems. The recorded-video workflow estimates depth and motion. It does not provide an integration into the pinned Godot NG viewport or demonstrate a reduction in live game frame time.

The guide identifies a modified, unsigned NVIDIA-derived runtime at a community mirror. No worker or runtime was installed or redistributed. Local PCI enumeration reported only Granite Ridge Radeon graphics. The [public NVIDIA SDK](https://github.com/NVIDIA/DLSS) and [developer documentation](https://developer.nvidia.com/rtx/dlss) remain the starting points for evaluating authorized integrations. Keep the hardware acceptance and neural rendering tasks open.
