# Desktop release 0.3.7 package audit — 2026-12-20

Release source and tag `v0.3.7` point to `f26ab14803deab30d416d34c0aecbfba371f8fcd`. The [complete package workflow](https://github.com/yeager/harbortownrollabout/actions/runs/50617996520) passed its gameplay scenarios, two tablet layouts, pinned Godot NG `a1e61e917` exports, Steam Deck graphics startup, and all four native package jobs. The tag-triggered follow-up skipped the already published package jobs. The later main commit `4e31b08e` adds only a Spanish layout review and is not part of the release tag.

The [public release](https://github.com/yeager/harbortownrollabout/releases/tag/v0.3.7) contains the Windows x64 installer, macOS Apple Silicon and Intel DMGs, and Linux portable, DEB, and RPM packages. All six downloaded assets passed the published `SHA256SUMS` check:

| Package | SHA-256 |
| --- | --- |
| Linux portable tar.gz | `196d4844abd367bc786098f719d934e18819227154dd94d2e205fbaba179390d` |
| macOS arm64 DMG | `1620fa8ae904c5de6a93236761e170295482f871a78849e50bfe842bae65cbce` |
| macOS x86_64 DMG | `fe01ae1fcb7b9e3717792a0333d163874883da2212af88b9513bd8357d0515c2` |
| Windows x64 installer | `3cfcc07b5bba13136ade8723d9dfe9a88a2859eb0b8100453a34941634d19b73` |
| Linux DEB | `e2bb882959ebb3b77857586afce8daeb6d8219d57a099eb158aa6298c71d64dc` |
| Linux RPM | `a28d8bbd61c0c9393e299cee62d8f8ec61b79d1c5df1538f0d1c2381e7f5e3a3` |

The native Windows job installed the Inno Setup package, compared all nine installed export files by SHA-256, and reached both startup markers without script errors. Both Mac jobs mounted their DMGs, verified ad-hoc signatures, architecture, minimum OS (arm64 13.00, Intel 11.00), app metadata and PCK, then reached both startup markers. Ubuntu 22.04 installed and started the DEB and portable archive; Fedora 43 installed and started the RPM. The local AMD machine also built the three Linux formats from the frozen source and started the extracted portable archive headlessly and with X11 graphics. These startup checks do not establish Windows gameplay frame rate.

The final Linux portable, DEB and RPM executable SHA-256 is `ec55948e254bec1f41a0644c8d070c8fda3521af67b67439a0abd69244cb0010`. Their resource pack and the Windows installed pack and both mounted Mac packs share SHA-256 `3861667c45e143ea6075a87fd6d38e648b9e5fbbddede2bdd961274ad47d8d10`. The downloaded pack contains 4,354 files; every internal MD5 passed, and the path audit found no private/source/test/Blender files. The final portable directory passed a redacted gitleaks scan. Staged and outgoing commit scans also passed. All release notes are English.

Local separately imported platform packs have different bytes in 158 generated Godot scene entries; all 4,354 paths and nongenerated payloads match. The published packages use one workflow import and share the exact pack hash above. No cross-platform FPS gain or native Windows RTX performance claim follows from this release.

## Linux package repository follow-up

The [APT import](https://github.com/yeager/debian-repo/actions/runs/50625767906), [RPM import](https://github.com/yeager/rpm-repo/actions/runs/50625773809), and [RPM/portable mirror](https://github.com/yeager/rpm-repo/actions/runs/50626130911) completed successfully from the published v0.3.7 assets. The two repository mirror releases contain byte-identical upstream packages: DEB SHA-256 `e2bb882959ebb3b77857586afce8daeb6d8219d57a099eb158aa6298c71d64dc`, RPM SHA-256 `a28d8bbd61c0c9393e299cee62d8f8ec61b79d1c5df1538f0d1c2381e7f5e3a3`, and portable tar.gz SHA-256 `196d4844abd367bc786098f719d934e18819227154dd94d2e205fbaba179390d`.

The public [APT Packages index](https://yeager.github.io/debian-repo/Packages) advertises `harbortown 0.3.7+apt1` for amd64. Its wrapper DEB SHA-256 `1cb9de6af774e21322332e62475193db736e2ffec7495a68b63b19301cf97b72` matches the index, and the wrapper's install script downloads the mirrored original v0.3.7 DEB and checks its upstream SHA-256 before installation. The public `InRelease` signature verified with the repository's published key, fingerprint `C7982569D1DCC5468A072D94D7B45ED27B9EBB63`; the signed Release SHA-256 for `Packages` matches the downloaded index.

The public [RPM metadata](https://yeager.github.io/rpm-repo/repodata/repomd.xml) advertises `harbortown 0.3.7-1` and its package checksum equals the upstream RPM SHA-256. These checks cover publication and integrity; they are not a fresh installed-game runtime test.
