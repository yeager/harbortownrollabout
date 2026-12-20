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

## Game-pinned engine build and local export

The engine revision pinned by the game's `tools/godot_engine.json` is `a1e61e9170d7ad3283da054b7c7618392f2b8b62`. A separate `git archive` of that revision was extracted to `pinned-engine/`; the same `ucrt-detect.patch` was applied there. The AccessKit, ANGLE and Mesa dependency directories under `pinned-engine/bin/build_deps/` are symlinks to the isolated dependency extracts in `engine/bin/build_deps/`. Neither active checkout changed.

Both pinned Windows templates built with exit 0 using the same SCons arguments above, changing only `target=template_release` (00:03:26.24) and `target=template_debug` (00:03:28.62):

| Target | SHA256 |
| --- | --- |
| `pinned-engine/bin/godot.windows.template_release.x86_64.ucrt.exe` | `01d81b5abdbd758dcd620abc4c47ce75a89ed01a05442b7d2d4fe7c554d7e2dc` |
| `pinned-engine/bin/godot.windows.template_release.x86_64.ucrt.console.exe` | `20237a6817045d2d923503e5fc0a716e819413f624ee3b6ed5b267fb1e706afb` |
| `pinned-engine/bin/godot.windows.template_debug.x86_64.ucrt.exe` | `67a6dfbb67ce0b8d9a310ca70ec6f23557a69133a1b0d26193621fb5d135a363` |
| `pinned-engine/bin/godot.windows.template_debug.x86_64.ucrt.console.exe` | `9df7e06598f8333fc999f6471d4c51a41108d4577de94b211252d3343c15e5f9` |

The game's committed `main` revision `6a68f6cf4ffed35d8419e173d2f044fb1f554f7b` was copied by `git archive` to `committed-game/`; uncommitted active work was excluded and preserved. Only that copy's `export_presets.cfg` was changed: `custom_template/debug` and `custom_template/release` point to the pinned UCRT GUI executables above, and `application/d3d12_agility_sdk_multiarch=false`. The locked Linux editor `/home/yeager/.local/opt/godot-harbortown/a1e61e9170d7ad3283da054b7c7618392f2b8b62/godot-harbortown-linux.x86_64` reports `4.8.stable_harbortown1.harbortown.a1e61e917`.

Import and export were run with `XDG_CONFIG_HOME=/home/yeager/.cache/harbortown-windows-open-build-1220/xdg-config`, `XDG_DATA_HOME=/home/yeager/.cache/harbortown-windows-open-build-1220/xdg-data`, and `XDG_CACHE_HOME=/home/yeager/.cache/harbortown-windows-open-build-1220/xdg-cache`, avoiding the user's normal Godot settings. Commands following those environment variables:

```sh
/home/yeager/.local/opt/godot-harbortown/a1e61e9170d7ad3283da054b7c7618392f2b8b62/godot-harbortown-linux.x86_64 --headless --path /home/yeager/.cache/harbortown-windows-open-build-1220/committed-game --editor --import
/home/yeager/.local/opt/godot-harbortown/a1e61e9170d7ad3283da054b7c7618392f2b8b62/godot-harbortown-linux.x86_64 --headless --path /home/yeager/.cache/harbortown-windows-open-build-1220/committed-game --export-release Windows /home/yeager/.cache/harbortown-windows-open-build-1220/exported-game/Harbortown-Rollabout.exe
```

Import and export both exited 0; logs are `game-import.log` and `game-export.log`. Outputs:

- `exported-game/Harbortown-Rollabout.exe`: PE32+ Windows x86-64 GUI, SHA256 `b79b521258614042d949fb47e3a752e8213270570fe3a3565afdd380f53e6a3a` (100 MB).
- `exported-game/Harbortown-Rollabout.pck`: Godot pack data, SHA256 `d42e302f9772c53c5612d726757627afc66b3e236bff69918d17b7c41ad1fabb` (463 MB).

The import log includes OBJ material warnings that ambient-light fields (for example `SleeveFabric`) are ignored by the PBR importer; these did not stop export. No build or export errors were observed.

This verifies a local cross-build and export of committed sources. NGX/DLSS and Agility are absent, and no Windows native run, graphics QA, or Windows RTX frame-rate test was performed. These files are local diagnostics, not a release or a replacement for the game's pinned distribution assets.

## Boule score counter main export

The latest pushed game `main` at `9f76e745` was archived into a fresh isolated copy and imported with pinned Godot NG `a1e61e917` under absolute `xdg-9f76e745` profile paths. Only that archive copy's Windows export preset pointed to the previously built pinned UCRT templates and set Agility false. Import and `--export-release Windows` both exited 0. The output PE32+ GUI EXE SHA-256 is `b79b521258614042d949fb47e3a752e8213270570fe3a3565afdd380f53e6a3a`; PCK SHA-256 is `0698a35c99a26065afde4d493da89c27b5856ca7587081eebbd32e24bfdd4abe`. Logs and outputs are under `/home/yeager/.cache/harbortown-windows-open-build-1220/` as `import-9f76e745.log`, `export-9f76e745.log` and `exported-game-9f76e745/`. This is a local cross-export, not a native Windows run, FPS measurement or release.

## Boule measuring reel main export

Game main `b80fb09e` was imported and cross-exported to Windows in an isolated archive using the pinned `a1e61e917` Linux editor and previously built open UCRT templates. Only the archive copy's export preset pointed to those templates and disabled Agility. Import and export exited 0. The PE32+ GUI EXE SHA-256 is `b79b521258614042d949fb47e3a752e8213270570fe3a3565afdd380f53e6a3a`; PCK SHA-256 is `ebc19cdddc21c6e2e1d970a36f56bb11ca085c62479bd85bfabfc264180bd0a2`. Logs and output are under `/home/yeager/.cache/harbortown-windows-open-build-1220/` as `import-b80fb09e.log`, `export-windows-b80fb09e.log` and `exported-game-b80fb09e/`. This is a local cross-export, not native Windows execution, RTX frame-rate verification or a release.
