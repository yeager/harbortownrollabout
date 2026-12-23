# Desktop release 0.3.9 package audit — 23 December 2026

[Harbortown Rollabout v0.3.9](https://github.com/yeager/harbortownrollabout/releases/tag/v0.3.9) is public from exact tag and game commit `e3a7a88caec07b31e4418e9d06b70097e52a0044`. The [tag workflow](https://github.com/yeager/harbortownrollabout/actions/runs/51193932208) passed the gameplay, tablet, export, graphical Linux/Steam Deck and native package jobs. The versioned Windows installer was installed and launched on Windows 2022, and its packaged performance-log path created a CSV with the expected header. Both macOS runners mounted their DMGs, verified their ad-hoc app signatures, compared the app pack with the export and launched the menu. Linux DEB and RPM packages installed and launched under Ubuntu 22.04 and Fedora 43. These checks do not establish Windows/macOS gameplay frame rates or long-session stability. The macOS apps are ad-hoc signed, not notarized.

All six public assets were downloaded locally and passed the published `SHA256SUMS` check. The GitHub asset digests also match:

| Package | SHA-256 |
| --- | --- |
| Linux portable tar.gz | `7a88393eb372e6d3fb90ce5c5675d52fa85d19a2b5cb7e6cfa44d3831b038950` |
| macOS arm64 DMG | `06280b48338c26dda5eb1d6d7e1f772ab06c17356956a577a2e1bd446bf429fa` |
| macOS x86_64 DMG | `13b4c36de2f791ec928d01c77c6cb6f42b0b8f69a3b2f40edbfe0ba61629e8d1` |
| Windows x64 installer | `44babc4f18bf9e5102865a061b25d3c6fb6d26202b3195088b0bc265f528e552` |
| Linux DEB | `b14c41caa6e060accb3886a3605e326cc2d4633fb39e98d5684548af28712153` |
| Linux RPM | `eef102cb3a5cba239aeb24e01f0b99816a6e04dd1357f30cc99cea55cbd99fbc` |

The portable archive and DEB carry a byte-identical PCK (`9e67eb725a548f7db64507fd89f1619d804e8c7f290223211e8a8e65c47c8618`), matching the Windows installed-file log and both mounted macOS app logs. The pinned Godot NG build 2 mounted the downloaded portable PCK and enumerated 4,512 visible resource paths; none matched excluded docs, tests, tools, source Blender, packaging, Git or credential-like path patterns. The portable and DEB outer file lists contain the expected executable, PCK, DLSS runtime and provenance/license, icon and package metadata. The downloaded files identify as the expected PE installer, DMGs with `koly` trailers, DEB, RPM and gzip archive. The RPM payload was not independently extracted locally; native Fedora installation and launch passed in CI.

A redacted gitleaks history scan of all 119 commits from v0.3.8 through v0.3.9 found no leaks. Release notes are in English. The dirty original development tree and locally generated import files were not included in the clean tag checkout. Any Linux APT/RPM index mirror update is tracked separately.
