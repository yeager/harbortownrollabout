# Local OSS Windows cross-build diagnostic — 2026-12-20

Source: Godot NG `e3d2808d90` snapshot from `git archive`, extracted under `engine/` in this cache. Active game and engine were not modified. No branch, push, PR, issue, release, or repin.

## Result

`template_release` built and linked with the open Ubuntu MinGW-w64 UCRT GCC 16.2.0 toolchain. SCons elapsed 00:03:31.83, exit 0. Outputs:

- `engine/bin/godot.windows.template_release.x86_64.ucrt.exe` — PE32+ Windows x86-64 GUI, SHA256 `549bb520421b8bee1b05dc35e6bd0339807b3ee7f074f53af1ab3f59455c7629`
- `engine/bin/godot.windows.template_release.x86_64.ucrt.console.exe` — PE32+ Windows x86-64 console, SHA256 `d7ed00525a71be4dbb59cafab1dac11951bc0acc9763135e90180b75052b6133`

The same command with `target=template_debug` completed in 00:03:20.81, exit 0:

- `engine/bin/godot.windows.template_debug.x86_64.ucrt.exe` — PE32+ GUI, SHA256 `f023fb9c70a9a806a4e9c11017e3edba4ddf3b8108b5498a293e21fc413d68c4`
- `engine/bin/godot.windows.template_debug.x86_64.ucrt.console.exe` — PE32+ console, SHA256 `57d0abdbfffea0d4571bfc563236d0dab2cfc008b2372d41f95f6b8039310e0d`

The same command with `target=editor` completed in 00:04:43.39, exit 0:

- `engine/bin/godot.windows.editor.x86_64.ucrt.exe` — PE32+ GUI, SHA256 `421262672526f01b35ec283e5e9b4a77eb88f98acf7f488cb113fe803139cda7`
- `engine/bin/godot.windows.editor.x86_64.ucrt.console.exe` — PE32+ console, SHA256 `97bbbfc63e1811a17945454ff399a1f96b05f97a02ee71e38d7ba4e8c17bd67e`

`objdump -p` on release and editor confirms `api-ms-win-crt-*` imports and no `MSVCRT.dll` import. Their import tables include expected Windows system DLLs. This checks linkage, not execution on Windows.

SCons dry build command lines show `VULKAN_ENABLED`, `D3D12_ENABLED`, `ANGLE_ENABLED`, and `ACCESSKIT_ENABLED`. Build command:

```sh
MINGW_PREFIX=/home/yeager/.cache/harbortown-windows-open-build-1220/ucrt-root/usr \
 scons platform=windows target=template_release arch=x86_64 use_mingw=yes use_llvm=no \
 vulkan=yes d3d12=yes accesskit=yes angle=yes ngx_sdk_path= debug_symbols=no \
 lto=none disable_path_overrides=no -j16
```

The isolated snapshot's `platform/windows/detect.py` selects the `x86_64-w64-mingw32ucrt-` tool prefix and appends `.ucrt` to object/output names.

Exact isolated `platform/windows/detect.py` edits in a clean `e3d2808d90` snapshot:

- In `get_mingw_bin_prefix`, set the `x86_64` entry of `ARCH_PREFIXES` to `x86_64-w64-mingw32ucrt-`.
- At the start of `configure_mingw`, add `env.extra_suffix += ".ucrt"` to isolate UCRT objects from the MSVCRT probe.

The full two-line patch remains in the cache as `ucrt-detect.patch` (SHA256 `28f0eb162f2a2f73c00bbafd4c7e6f3a64f2f9eff72c5ad590c81f4700ab664e`).

## Dependencies

Open prebuilt Godot libraries downloaded from published releases:

- AccessKit C 0.23.1 ZIP SHA256 `b9b42ccf2443c880afdb69057347c0d359e10865e29c35bff92ef7a4981ec3f7`
- ANGLE static `chromium/8118.1` x86_64 GCC ZIP SHA256 `6512b59ee80e5900dbc4b512537e92a073778f0c25823bb69f3107654bb3997a`
- Mesa NIR static `25.3.1-3` x86_64 GCC ZIP SHA256 `dc98a962ac90613a4fccf29082d34b12fcb97bf3819517125bc3d1c86ed31afc`

Open Ubuntu UCRT toolchain `.deb` files extracted in `ucrt-root/`, hashes in order `binutils`, `g++`, `gcc-runtime`, `gcc`, `mingw-common`, `mingw-ucrt-dev`:

Downloaded using `apt download` from the Ubuntu `stonking/universe` package index (`http://archive.ubuntu.com/ubuntu/`). Exact package names, versions, and URLs:

| Package | Version | URL |
| --- | --- | --- |
| `binutils-mingw-w64-x86-64-ucrt` | `2.47-6ubuntu1+13.3build1` | `http://archive.ubuntu.com/ubuntu/pool/universe/b/binutils-mingw-w64/binutils-mingw-w64-x86-64-ucrt_2.47-6ubuntu1+13.3build1_amd64.deb` |
| `g++-mingw-w64-ucrt64` | `16.2.0-3ubuntu1+29ubuntu3` | `http://archive.ubuntu.com/ubuntu/pool/universe/g/gcc-mingw-w64/g++-mingw-w64-ucrt64_16.2.0-3ubuntu1+29ubuntu3_amd64.deb` |
| `gcc-mingw-w64-ucrt64-runtime` | `16.2.0-3ubuntu1+29ubuntu3` | `http://archive.ubuntu.com/ubuntu/pool/universe/g/gcc-mingw-w64/gcc-mingw-w64-ucrt64-runtime_16.2.0-3ubuntu1+29ubuntu3_amd64.deb` |
| `gcc-mingw-w64-ucrt64` | `16.2.0-3ubuntu1+29ubuntu3` | `http://archive.ubuntu.com/ubuntu/pool/universe/g/gcc-mingw-w64/gcc-mingw-w64-ucrt64_16.2.0-3ubuntu1+29ubuntu3_amd64.deb` |
| `mingw-w64-common` | `13.0.0-2ubuntu1` | `http://archive.ubuntu.com/ubuntu/pool/universe/m/mingw-w64/mingw-w64-common_13.0.0-2ubuntu1_all.deb` |
| `mingw-w64-ucrt64-dev` | `13.0.0-2ubuntu1` | `http://archive.ubuntu.com/ubuntu/pool/universe/m/mingw-w64/mingw-w64-ucrt64-dev_13.0.0-2ubuntu1_all.deb` |

All six `.deb` files are retained in `ucrt-debs/`.

```text
bffd23e76902b187608b62b793aca1facd2f5a18e7ddb80584e93545bbc306ee
178e96761d384bd3151e1349442ceabc96fd6989eab225a01015e4fd39ecfd30
8b48987007588a8ea7cb729582d540cf51205ff39b3e69c375b10d8302ab7410
ef5aa8fbc88203073dff86056de49ab980076608eaf7b5b795c85c008f2906e3
da9b2cb14134ca0ef3a31302df50295a2dd6fee7aa4fd888b11c6f72f8ab939e
d680c0135268b147f4b870a4a69b40cc7450a2c1a7244ebaacd9e7f97bf33986
```

The first MSVCRT MinGW build compiled but failed at final link on ANGLE's `__imp_mbsrtowcs`. Injecting UCRT into that link produced a double definition with MSVCRT; a consistent UCRT compiler and runtime fixed the link. Details in `build.log`, `build-ucrt-link.log`, and `build-ucrt.log`.

## Limits

This is **not feature complete**: NVIDIA NGX/DLSS is deliberately disabled because this engine's NGX build is restricted to MSVC; D3D12 Agility redistributable and Microsoft SDK/Build Tools were not used. No license entitlement was presumed. No Wine executable was available, so verification consists of successful C++ compile/link, PE format and import inspection, not a Windows native run. Linux builds or Wine diagnostics cannot establish Windows RTX performance. No game pin or normal profile was changed.

All six output SHA256 values above were independently rechecked after the builds completed and matched.
