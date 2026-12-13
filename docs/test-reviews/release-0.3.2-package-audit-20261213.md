# Desktop release 0.3.2 audit — 2026-12-13

[Public release](https://github.com/yeager/harbortownrollabout/releases/tag/v0.3.2), published 2026-12-13 at 20:46:11 UTC. Source/tag: `9c327a5ea7510b2896f031eec4b1ec8e4f837dd7`. Main was fast-forwarded to that verified commit before publication. Later documentation does not change the tagged runtime. Android/iPad signing remains deferred.

## Source and engine provenance

The isolated release checkout was based on 3343537da; original dirty worktrees and indexes were preserved. The selected graphics/runtime and shared traffic-contact corrections were reviewed independently from unfinished asset/native profiling experiments. Staged and outgoing history scans found no secrets. Unused mobile signing identity was removed from the candidate export preset.

Pinned Godot-ng source: `a1e61e9170d7ad3283da054b7c7618392f2b8b62`, tag `harbortown-4.8-stable-1`, based on official 4.8 stable. [Portable engine run 49146772670](https://github.com/yeager/godot-ng/actions/runs/49146772670) rebuilt Linux on Ubuntu 22.04 and reused validated same-source Windows/macOS outputs. All four public engine asset sizes/digests, archive member sets/CRCs, binary signatures, complete third-party notices and source provenance passed review. Editor and matched templates are installed; game lock and template receipt match.

The original Ubuntu 24-built Linux engine required GLIBC 2.38 and was rejected before publication. The actual published editor/debug/release binaries require at most GLIBC 2.35; game DEB/RPM dependencies declare 2.35. Mac binaries require Apple Silicon macOS 13.0 / Intel 11.0, confirmed in actual Mach-O load commands and final bundle metadata.

## Game build and installation evidence

[Original export run 49155469381](https://github.com/yeager/harbortownrollabout/actions/runs/49155469381) passed 111 unique gameplay scenarios, both tablet layouts in seven languages, all exports and graphical Linux/Steam Deck startup checks. Its Mac packaging check then failed because the new comparison assumed the wrong original PCK filename. No failed Mac package was published.

The workflow-only correction locates exactly one resource pack in the export ZIP. [Final package run 49159299701](https://github.com/yeager/harbortownrollabout/actions/runs/49159299701) passed all jobs, reusing those successful exports only after checking repository/workflow provenance, completed successful export job and identical tracked game source; only packages.yml differs between 8cc2fd9c1 and 9c327a5ea. Actual provenance acceptance and six negative controls were checked locally. Export source was not rebuilt or changed during package repair.

| Package | Native installation/startup | Local archive/content review |
| --- | --- | --- |
| Windows x64 installer | Installed and launched on Windows 2022; nine actual installed export-file hashes match | Twelve installed paths reviewed, exact installer digest; pinned NVIDIA/Microsoft runtimes and full notices match |
| macOS arm64 DMG | Mounted, strict signature/architecture/name/PCK verified and app launched on Apple Silicon | All 18 paths, native architecture, 13.0 minimum, global/localized names, license and exact PCK |
| macOS x86_64 DMG | Mounted, strict signature/architecture/name/PCK verified and app launched on Intel | All 18 paths, native architecture, 11.0 minimum, global/localized names, license and exact PCK |
| Linux DEB | Installed and launched on Ubuntu 22.04 | Exact nine payload paths, executable 0755, symlink, desktop name, notices and dependency minimum |
| Linux RPM | Installed and launched on Fedora 43 | Same exact payload/content and dependency checks with a cache-local RPM database |
| Linux portable tar.gz | Extracted and launched on Ubuntu 22.04 | Exact seven regular files, hashes and executable permissions |

Mac apps use ad-hoc signing; the Applications link points to /Applications. Both public display names and Linux .desktop/Windows names are Harbortown Rollabout. Local innoextract 1.9 does not support Inno 6.7.1, so Windows review uses actual native installation, installed-file hashes and the exact reviewed installer digest.

All six downloaded artifacts pass SHA256SUMS and all seven public GitHub asset digests/sizes match the reviewed local files. The installed Linux export also passes fresh-profile local headless startup with main-menu/speedometer markers. Its instant shutdown warns about 244 ObjectDB instances; no logged script/native errors were accepted. Native startup checks are not a Windows RTX gameplay benchmark.

## Resource-pack policy

Linux, Windows, original Mac ZIP and both final Mac DMGs contain the exact same PCK:

`a05b41191737bee0e2bc23de1441f848814796eb7ea60af91ef7dd591f933a88`

The isolated enumerator reviewed 2,587 resource paths and found zero forbidden source/private/key/config paths. Tests, tools, review documents, original family photos and Blender source are excluded. A separate actual synthetic PCK containing a forbidden Blender-source path was rejected. Only approved game artwork is shipped.

The portable native/FSR1/FSR2 and OpenGL city captures were inspected locally. Seventeen installer/runtime Python checks and all six translation catalogs (1,075 messages each) passed. Shared avenue contacts include 480 moving-route steps, full rounded-route/post clearance, stopped/released BMW/post fixtures and turn footprints. The wheel/timetable fixtures now advance independent trains or isolate timetable traffic; movement, signed wheel rotation, indicator/cancellation and collision assertions remain.

## Published artifact hashes

| File | SHA-256 |
| --- | --- |
| harbortown-0.3.2-linux-x86_64.tar.gz | `a1350021b6fe871943867afcee0a794f66f535c047468060f1368122464e5bda` |
| harbortown-0.3.2-macOS-arm64.dmg | `9a83eaeef0da68fa62046ccdb41bfa1a07859585e8cce92bc192ac96ffe7aa3b` |
| harbortown-0.3.2-macOS-x86_64.dmg | `6c3f8bc4932bb6e8edcb6849ceab9329a3755aa02e6c00b63c1ad1f49897bf13` |
| harbortown-0.3.2-windows-x64.exe | `636a921bf12ff0c8b7402a2ed80e62337c62665cfc2aec8863ace3d90ad11482` |
| harbortown-0.3.2-x86_64.deb | `07eabbd2109cf156b43a0243eedb94d9916521a5211fe938d1a6b4392313cdae` |
| harbortown-0.3.2-x86_64.rpm | `5c59db7d57730e1542c3063a368b267670dc166915f7aebb6d58df302989e151` |

## Repository mirrors

Exact official DEB/RPM copies are publicly mirrored under each repository's `harbortownrollabout-v0.3.2` release. Mirror-asset sizes and SHA-256 digests match the reviewed official files above.

[Debian import 49161724957](https://github.com/yeager/debian-repo/actions/runs/49161724957) completed successfully. The canonical signed APT source exposes `harbortown 0.3.2+apt1`. An isolated APT cache verified the documented public-key fingerprint and signed metadata, found/downloaded the package, and executed its real configuration script under a temporary DPKG_ROOT. It downloaded the mirrored official DEB, verified the pinned checksum and installed all five reviewed game/runtime files byte-for-byte. Repeated configuration, fresh-profile headless startup, rooted removal and temporary-directory cleanup passed. System APT sources and the system package database were unchanged.

[RPM import 49161727940](https://github.com/yeager/rpm-repo/actions/runs/49161727940) completed successfully. The actual public RPM metadata exposes harbortown 0.3.2-1 x86_64 with verified repomd/primary checksums, exact package checksum, mirrored URL and glibc 2.35 dependency. Native Fedora installation is covered above; no local DNF client was used.

The automatic tag-push run 49161702005 completed successfully without replacing published assets. The six reviewed package files remain unchanged.

## Remaining hardware limits

Windows RTX 4060 city performance is not accepted as resolved. Real RTX DLSS quality/performance, HDR-display behavior, MetalFX and VRS-hardware acceptance remain open. No frame generation/ray reconstruction claim. Unverified native pair-cache/profiler experiments remain excluded.

Raw logs, full member/path lists, SHA256SUMS, native installed-file hashes and JSON reviews are retained locally under ~/.cache/harbortown-tests/release-0.3.2-review/. All release notes are English.

After public digest verification, redundant downloaded Windows/Mac/RPM/portable packages and Windows/Mac exports were removed (3638732601 bytes). The current DEB and Linux executable/PCK/runtime files remain for local installation/performance work; full review JSON, native logs, member lists and checksums remain. Exact removed artifacts remain public. Cache cleanup manifest: cache-cleanup.json. No source or original dirty worktree was deleted.
