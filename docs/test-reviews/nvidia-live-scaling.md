# DLSS quality and SDR sharpening

The first DLSS selection still requires a Vulkan Forward+ restart. After a successful save, an active DLSS viewport can switch input scale immediately. A pending renderer switch or unavailable runtime leaves the viewport alone. DLSS owns anti-aliasing while active. Saved smoothing and resolution preferences survive fallback.

The SDR canvas shader adapts the directional sharpening pass from NVIDIA Image Scaling 1.0.3 ([NVSharpen](https://github.com/NVIDIAGameWorks/NVIDIAImageScaling/blob/main/NIS/NIS_Scaler.h), [slider parameters](https://github.com/NVIDIAGameWorks/NVIDIAImageScaling/blob/main/NIS/NIS_Config.h)). The shader includes the MIT notice. It runs after scene rendering and before the HUD. HDR output requests and HDR 2D bypass the pass.

## Local checks

- Godot NG 26443087b on AMD Radeon Linux reported NGX compiled and DLSS unavailable. The headless graphics_dlss scenario with --expect-ngx exercises the five scale transitions with simulated availability, pending changes, suppression of extra smoothing and fallback.
- The graphical graphics_dlss scenario passed in Compatibility and Forward+. Soft edges changed while the HUD sample and flat patch stayed identical. Turning the effect off restored the full test crop.
- In a fixed daylight aviation museum view at 960 × 760 on Forward+, the settings control saved each change. After two warm-up blocks, four blocks per setting measured 48 frames each after 12 settling frames. Median wall time per frame was 27.45 ms off and 28.06 ms at 50% with 719 and 720 draw calls respectively. Individual blocks overlapped. This is a local cost estimate.
- On RTX, check real NGX activation, image stability during switches, native DLAA, loss of runtime support and frame times separately for Linux and Windows. These remain unverified.
