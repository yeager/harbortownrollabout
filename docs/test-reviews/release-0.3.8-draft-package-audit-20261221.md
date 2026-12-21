# Harbortown Rollabout 0.3.8 draft package audit

- **Source and state:** [Game packages run 50717150488](https://github.com/yeager/harbortownrollabout/actions/runs/50717150488) completed successfully from commit `2f8c868bd1123292f18f07e98f469181e6e73b7c`. The `v0.3.8` GitHub release targets that exact commit and remains an **unpublished draft**. Its release notes are in English.
- **Gameplay and platform checks:** The export job passed its 132 gameplay scenarios, scenario-runner and installer checks, and graphical Linux Steam Deck mode check. Native packaging jobs passed Windows x64 installer installation and launch, macOS Intel and Apple Silicon packaging checks, and Linux package launches on Ubuntu 22.04 and Fedora 43. These checks do not measure Windows or macOS frame rate or establish extended stability.
- **Downloaded artifacts:** All six files in `verified/` passed `sha256sum -c SHA256SUMS`: Windows x64 EXE, macOS x86-64 and arm64 DMGs, and Linux x86-64 tar.gz, DEB, and RPM. The draft also has the `SHA256SUMS` asset.
- **Package content:** The Linux tar archive contains the executable, `harbortown.pck`, icon, game license, NVIDIA DLSS license and provenance, and Linux DLSS library. The DEB contains the executable and PCK under `/usr/lib/harbortown/`, launcher symlink under `/usr/bin/`, desktop entry, icon, copyright notice, and NVIDIA DLSS license, provenance, and library.
- **Secret scan:** `gitleaks detect --source . --redact --log-opts='v0.3.7..2f8c868bd1123292f18f07e98f469181e6e73b7c' --no-banner` scanned 118 commits and found no leaks.

**Release gate:** This audit covers the numbered draft and downloaded artifacts. Publication requires the user's explicit release request or approval. No Windows or macOS FPS claim is supported by these checks.
