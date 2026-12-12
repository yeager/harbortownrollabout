# Desktop release 0.3.1 package audit — 2026-12-12

[Public release](https://github.com/yeager/harbortownrollabout/releases/tag/v0.3.1), published 2026-12-12 01:54:18 UTC. Game commit and version tag: `f9a6cabbf7346ddc697964424d0b2a7d73f047de`. Main was fast-forwarded to that verified game commit. Later review-documentation changes do not change its runtime.

## Build and installation evidence

[Workflow 48911694880](https://github.com/yeager/harbortownrollabout/actions/runs/48911694880) completed successfully, including the full game-scenario gate, seven-language tablet layouts in both sizes, exports, graphical Steam Deck startup checks and all native package jobs.

| Package | Native verification | Local content review |
| --- | --- | --- |
| Windows x64 installer | Installed and launched on Windows 2022 | Native installed-file list reviewed; exported PCK matches other platforms |
| macOS arm64 DMG | Mounted, signature verified, app launched on Apple Silicon | APFS file list, executable architecture, names and PCK checked |
| macOS x86_64 DMG | Mounted, signature verified, app launched on Intel | APFS file list, executable architecture, names and PCK checked |
| Linux DEB | Installed and launched on Ubuntu 22.04 | Six payload paths, executable, PCK, icon, license and desktop name checked |
| Linux RPM | Installed and launched on Fedora 43 | Same six payload paths and content checked |
| Linux portable tar.gz | Extracted and launched on Ubuntu 22.04 | Exactly executable, PCK, icon and license; each hash checked |

All six downloaded artifacts passed the published `SHA256SUMS`. The Linux export also passed a fresh isolated local headless startup. It reported the main menu and speedometer needle ready; shutdown warned about ObjectDB instances. Native startup checks are not a Windows RTX 4060 gameplay benchmark.

Both Mac bundles use executable `harbortown`, display name **Harbortown Rollabout**, macOS minimum 11.0 and ad-hoc signing. English localized names match; the empty Swedish locale inherits the verified global name. The Applications link points to `/Applications`. Linux desktop entries and the Windows installer source use the same public display name.

The Linux executable's highest required GLIBC symbol version is 2.34, matching declared minimum dependencies. DEB and RPM dependency fields include graphics/display, audio, font and system libraries. The DEB accepts `libasound2t64 | libasound2`. The isolated RPM metadata reader uses a cache-local database; an initial default database query could not create a system keyring lock and was rerun with the local database.

The stable local innoextract 1.9 cannot parse this Inno Setup 6.7.1 installer. Windows review therefore uses the successful native install and its actual installed-file list: game executable, PCK, LICENSE and generated uninstall executable/data. The tool's unsupported-format/checksum warning is not an installer corruption finding; the installer passes its published SHA-256 and installs successfully on Windows. [Extractor compatibility](https://constexpr.org/innoextract/).

## Resource-pack policy

Linux and Windows exports, the Mac export ZIP and both final Mac DMGs contain the exact same PCK:

`90f016e56279496f9aeaa97229a0f65d6caa8389dda2ae2802d29a9a3b203813`

The isolated pack enumerator reviewed 2,573 resource paths and found zero forbidden source/private/key/config paths. The current SandCat model and thumbnail, restored container model, map-address script and current full-length tram resources are present. No tests, tools, review documents or Blender source files are shipped. A benign synthetic pack with a forbidden Blender-source path was rejected by the same checker.

The outgoing 15-commit history passed the required redacted secret scan before main was pushed. Only approved game artwork is included. This is a package review, not a claim that every model has reached the requested final quality.

## Publication and mirrors

The tag-triggered duplicate build [48915823308](https://github.com/yeager/harbortownrollabout/actions/runs/48915823308) was cancelled before it could rebuild or replace the reviewed assets. The successful manual build remains the release provenance.

Exact official DEB/RPM copies are publicly mirrored in the respective repositories' `harbortownrollabout-v0.3.1` releases. GitHub's mirror-asset SHA-256 digests match the locally verified official files:

- DEB: `b458bf9ad742690f6314079186501aa2c0b9f4d430385818da866dc3fdd28cad`
- RPM: `e472b7efed41d99b143bd049c17bdd4a7408a483f70ba41b9680c56171675824`

RPM import [48915860576](https://github.com/yeager/rpm-repo/actions/runs/48915860576) completed successfully. The public RPM index exposes `harbortown 0.3.1-1 x86_64`, with verified repomd/primary checksums, mirror URL, package checksum and glibc dependency. No local DNF client is available, so this is a direct repository-metadata check; native Fedora installation is covered above.

Debian import [48915857392](https://github.com/yeager/debian-repo/actions/runs/48915857392) completed successfully. After Pages deployment, the canonical signed APT source exposes `harbortown 0.3.1+apt1`. An isolated APT cache verified the documented public key, refreshed signed indexes and downloaded the package. Its actual configuration script then downloaded the real mirrored official DEB, verified the pinned checksum and installed the exact reviewed executable/PCK under a temporary `DPKG_ROOT`. A repeated configure preserved the payload; fresh headless startup passed; rooted removal and temporary-directory cleanup passed. This exercises the installer without registering a system package. System APT sources and the system package database were not changed.

All 14 older GitHub release descriptions were read and confirmed to be English. The new release uses the English notes maintained in `docs/release-notes-0.3.1.md`.

## Retained local evidence

`~/.cache/harbortown-tests/release-f9a6cabbf/` retains SHA256SUMS, the pack file list, Linux/Mac package-review JSON, mirror/index/installation reviews and native job logs. The latest DEB and Linux executable/PCK remain for current local installation/performance work. After confirming the public asset digests again and checking that files were unused, ten redundant downloaded/generated exports and package copies were removed (3,539,029,395 bytes); exact copies remain in the public release. The cleanup manifest is `cache-cleanup.json`. Cache helpers `audit-pck-files.gd`, `audit-linux-packages.py` and `audit-mac-packages.py` perform the checks. Temporary extracted Linux payload directories were automatically removed after verification. No private signing keys were downloaded.

## Follow-up workflow protection

A workflow-only follow-up skips a tag-push build if that release is already published, and prevents the upload step from overwriting published release assets. New tags and drafts retain their normal build/review path; explicit manual rebuilds can still produce artifacts for review. The game runtime and the released package contents remain at the commit above.

Actionlint 1.7.12 passed. Read-only integration checks used the actual published v0.3.1 release, an existing draft and manual-dispatch context: published tags skip; draft tags and manual dispatch continue. The published upload step exits without mutation; the draft step reaches upload. A test hook blocked all mutating GitHub commands in these checks, so no synthetic fixture assets were uploaded.
