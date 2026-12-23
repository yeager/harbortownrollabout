# Desktop release 0.3.10 package audit — 23 December 2026

[Harbortown Rollabout 0.3.10](https://github.com/yeager/harbortownrollabout/releases/tag/v0.3.10) is public from exact tag and game commit `0298f38bcd3e343803f7a46dda61e442d5544f39`. The [tag workflow](https://github.com/yeager/harbortownrollabout/actions/runs/51268688041) passed localization, the full gameplay scenario gate, tablet layout checks, a graphical elevated screenshot check, platform exports, and a graphical Linux Steam Deck mode check. Native packaging jobs passed on Windows 2022, Ubuntu 24.04, macOS Intel and macOS Apple Silicon. The Windows job installed and launched its installer and verified that the packaged game creates a performance CSV at a writable profile path. Linux packages installed and launched on Ubuntu 22.04 and Fedora 43; the portable archive launched on Ubuntu 22.04. Each macOS runner mounted its DMG, verified its ad-hoc app signature and exported PCK, and launched the menu. These checks do not establish Windows or macOS gameplay frame rates or long-session stability. The macOS apps are ad-hoc signed, not notarized.

All six public assets were downloaded locally and passed the published `SHA256SUMS` check:

| Package | SHA-256 |
| --- | --- |
| Linux portable tar.gz | `1bf243d9cbfa3c46042ac19b42d1e92e913f5c6642f4e55ec71f2eb02da26166` |
| macOS arm64 DMG | `e7f3d7cd3061f7b2785a2dcfafe97a2601d0b94966802394adf4ebc192dda6cb` |
| macOS x86_64 DMG | `fa8205a6dd6f59749c5d875c6cd9020314b65ef55e66cca3d3d46d37c886597b` |
| Windows x64 installer | `5b0186bffa22a9eb1b7665d9add178fddba9296a6f3d7ff44b8674a3f895bcd1` |
| Linux DEB | `932a193f0351695fa01bb59b45152de2172bd1f0235448de25dcf422e6478630` |
| Linux RPM | `e24f2c19cd0205211241bc2c66b19f623d39e810ebf25157555c9e7c6b975a58` |

The downloaded portable and DEB carry a byte-identical PCK (`2aac7103032b5e35b874b293088fd29388ddd9b59db7f852e0e6a6f0ab6cd8e3`). The pinned Godot NG build 2 mounted the downloaded portable PCK and enumerated 4,539 visible `res://` paths; none matched excluded docs, tests, tools, packaging, source Blender or credential-like path patterns. The archive has the expected executable, PCK, DLSS runtime and provenance/license, icon and license files. Downloaded files identify as the expected PE installer, DMGs, DEB, RPM and gzip archive. The RPM payload was not independently extracted locally; native Fedora installation and launch passed in CI.

The downloaded portable executable reached the main menu and speedometer checks locally with the pinned Godot NG build 2. Release notes are in English. The dirty original development tree and locally generated import files were not included in the clean tag checkout. No general FPS increase is claimed.

## Linux repository mirrors

The [APT import](https://github.com/yeager/debian-repo/actions/runs/51276298403) and [RPM import](https://github.com/yeager/rpm-repo/actions/runs/51276298408) both completed successfully and deployed their public indexes. The public [APT Packages index](https://yeager.github.io/debian-repo/Packages) advertises `harbortown 0.3.10+apt1` for amd64. Its wrapper DEB SHA-256 `f39846d228b6f66e4915b597fe6adf1f4431237bbda2e2c49bf1ee4ec248fdf5` matches the downloaded wrapper and the index. The wrapper's installation script pins the upstream release DEB to `932a193f0351695fa01bb59b45152de2172bd1f0235448de25dcf422e6478630`. The public `InRelease` signature verified with the published repository key, fingerprint `C7982569D1DCC5468A072D94D7B45ED27B9EBB63`; its signed `Packages` SHA-256 is `72d240289c4864ff9ccfdddb19521da879108564432f36410ba6ddcfd501f467`, matching the downloaded index.

The public [RPM metadata](https://yeager.github.io/rpm-repo/repodata/repomd.xml) declares a primary archive with SHA-256 `9252e9a4c2869602a88e08c3e1baefb68ca9265e877ea5a5e31147075b0f043c`, matching the downloaded archive. That archive advertises `harbortown 0.3.10-1` and the released RPM digest `e24f2c19cd0205211241bc2c66b19f623d39e810ebf25157555c9e7c6b975a58`.
