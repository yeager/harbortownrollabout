# Local Godot NG platform-build gate · AMD, 20 December 2026

The active Godot NG source `e3d2808d90` was clean during this audit. Its matched Linux editor and release/debug templates had already been built and tested locally; no duplicate Linux build was needed. The isolated cross-MSVC SCons patch still passed `git apply --check` against this source revision, which verifies applicability only. No Microsoft CRT/Windows SDK sysroot or macOS SDK/toolchain was present, so no complete Windows or macOS artifact was produced. The older MinGW/Wine diagnostic build omits production graphics components and had WinRT errors; it is not a native Windows or RTX acceptance test.

A permitted source and applicable rights for the Microsoft build components must be established before installing them. [Microsoft's Visual Studio licensing guidance](https://www.microsoft.com/licensing/guidance/Visual-Studio#VisualStudioBuildTools) describes Build Tools rights and exceptions. A macOS SDK/toolchain source is also required for a complete local macOS build. Native platform checks and Windows RTX performance remain open. No engine pin, game default, active source, or release changed.

Private audit and patch location: `~/.cache/harbortown-platform-build-audit-1220/README.md` and `~/.cache/harbortown-windows-sdk-probe/cross-msvc-sysroot.patch`.
