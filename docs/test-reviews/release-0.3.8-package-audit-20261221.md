# Desktop release 0.3.8 package audit — 21 December 2026

The public [v0.3.8 release](https://github.com/yeager/harbortownrollabout/releases/tag/v0.3.8) and tag point to game source `029efb7d71d23bb1f68ad632b74b60cead3f96a5`. The [complete native package workflow](https://github.com/yeager/harbortownrollabout/actions/runs/50790873336) succeeded at that exact SHA. Its export log records 132 distinct gameplay scenarios with exit zero, both tablet layouts, all platform exports, and graphical Linux/Steam Deck startup. Windows 2022 installed and launched its package; macOS Apple Silicon and Intel mounted and launched their DMGs; Ubuntu 22.04 and Fedora 43 installed and launched Linux packages. These native checks establish startup, not Windows/macOS gameplay FPS or extended stability.

All six published assets were downloaded locally and passed the published `SHA256SUMS` check. The GitHub asset digests match those sums:

| Package | SHA-256 |
| --- | --- |
| Linux portable tar.gz | `df92bc3a4e65fa2dacaafb173ba44284b195311f567dd80b513ab46cc8119cd4` |
| macOS arm64 DMG | `1ea2efc823e07ef31fd3189ad2b67e5c83814b580941c7830647610ad2934853` |
| macOS x86_64 DMG | `89578fd0d21eb82936ab60f092c132fdfd2d26c13afa6e5b3b35e4a7eb8925df` |
| Windows x64 installer | `42e5758103802c96d0a95bf604044a6c47a46096796b7405d7e3e514c91cb11c` |
| Linux DEB | `4c4c33d2cff9aebeee5777b09910c7b728b2cd6246d8e64080e4216394f2a470` |
| Linux RPM | `02dccd6ce410d71e41c1af81244262a25dd89dc6aa21341821a123cfe0c76888` |

The Linux portable and DEB carry a byte-identical PCK (`a609a8b736c62cdde4759450234fac54168b9c9ab41fc53fa0063a0e23d5d579`). The pinned Godot NG build 2 mounted the portable PCK and enumerated 4,387 visible resource paths; none matched the specified excluded source, test, documentation, package, or credential-like path patterns. The portable outer archive and DEB file list contain the expected executable, PCK, DLSS runtime/license/provenance, icon and package metadata. A redacted gitleaks history scan of 177 commits since v0.3.7 found no leaks. Release notes are in English. The active dirty development tree was excluded from the build.

## Linux repository follow-up

The [Debian import](https://github.com/yeager/debian-repo/actions/runs/50798830003) passed and the public [APT Packages index](https://yeager.github.io/debian-repo/Packages) advertises `harbortown 0.3.8+apt1` for amd64. Its wrapper DEB SHA-256 `ecbc4fe4c2a83c4e5daeef9fdcbc413513166f43351a5fdf73d27082ccf9d063` matches the index. The downloaded wrapper's install script pins the mirrored upstream DEB to `4c4c33d2cff9aebeee5777b09910c7b728b2cd6246d8e64080e4216394f2a470`, the same digest as the published game asset. The Debian mirror release also has that upstream digest.

The [RPM/portable mirror](https://github.com/yeager/rpm-repo/actions/runs/50798835164) published byte-identical copies of the RPM and Linux portable archive. The first RPM index run failed at public GitHub API rate limiting in its validator, after import and mirror but before commit. Authenticated release-metadata requests were verified locally against 171 indexed RPMs and pushed directly to `yeager/rpm-repo/main` as `d46b02e`. The [rerun](https://github.com/yeager/rpm-repo/actions/runs/50800099468) passed validation and Pages deployment. The public [RPM metadata](https://yeager.github.io/rpm-repo/repodata/repomd.xml) now advertises `harbortown 0.3.8-1`, with upstream SHA-256 `02dccd6ce410d71e41c1af81244262a25dd89dc6aa21341821a123cfe0c76888` and the v0.3.8 mirror URL.

The tag-triggered package workflow skipped export, packaging and upload because the release was already public, preserving the reviewed assets. Windows RTX 4060 gameplay FPS remains unmeasured; the Linux AMD timing claim in the English release notes is scoped to its earlier paired route.
