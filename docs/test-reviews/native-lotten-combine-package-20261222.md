# Lotten and Trionn native package gates

Both non-release workflows completed successfully on the pinned Godot NG build 2. They created package artifacts; the release job was skipped.

| Game revision | Workflow | Result |
| --- | --- | --- |
| `7bdc7afd6b4f0b599598036704b3cbc6260e4b01` | [51062628182](https://github.com/yeager/harbortownrollabout/actions/runs/51062628182) | Gameplay, exports, Linux, Windows, Intel macOS and Apple Silicon macOS package jobs passed |
| `038beba7dbc496f633c41d71edde696f347a94cb` | [51071983060](https://github.com/yeager/harbortownrollabout/actions/runs/51071983060) | The same full gate passed with stable Lotten colliders and the north parking apron, including their registered regressions |

The first run produced the six `0.3.8-ci.72` packages. Root downloaded all six for inspection. The second run's packages still require their own downloaded-artifact review before a public release; its successful jobs do not substitute for that review.

## Downloaded 7bdc7afd artifacts

DEB, RPM and portable Linux executable/PCK payloads have identical SHA-256 digests. The portable and DEB file inventories were read directly; GNU cpio read the RPM payload. The current 7-Zip CPIO reader rejected the first symlink header, so its partial RPM listing is excluded. The native job also installed and launched DEB/portable on Ubuntu 22.04 and RPM on Fedora 43.

Both downloaded macOS DMGs passed 7-Zip archive checks. Their app/resource inventories contain the expected binary, PCK, icon, license, privacy declaration, localization and signature files. Extracted PCK digests match the native mounted-app log. The native jobs mounted the images, verified the ad-hoc app signatures with `codesign --verify --deep --strict`, and launched the corresponding Intel/Apple Silicon binaries headlessly to the menu and speedometer checks. This is not a notarization or graphical-performance result.

The native Windows installer inventory contains 12 files, including its standard uninstaller and game license. All nine exported game/runtime files matched their installed SHA-256 digests. The installed binary passed menu/speedometer startup. Its separate graphical capture-path check wrote the expected `performance-capture.csv` placeholder with valid headers beneath the isolated user-data directory. It did not measure gameplay FPS or prove completed capture rows. Local innoextract 1.9 cannot read this installer loader revision; no result from that tool is used as installation evidence.

Windows and Linux PCKs are byte-identical in this run. The downloaded Linux PCK contains 4,388 paths, with no development-source, private-key or original-photo filename matches. Running the pinned editor against that exact PCK also passes the ferry idle regression: both ends, real local walking/turning interruption, two 1,500-frame wave holds and 480 bridge-ray checks. This resource-level check is distinct from the actual native executable startup checks.

Evidence and the six package checksums are retained at `/home/yeager/.cache/ht-native-7bdc7afd-51062628182/`: `full.log`, `SHA256SUMS`, `linux-payload-manifests.json`, `rpm-payload-verified.json`, `macos-payload-manifests.json`, `windows-native-manifest.json`, `pack-files.json` and `exported-ferry-idle.log`.

## Limits and current source

These gates verify packaging, installation, resources and startup. They do not establish Windows/macOS FPS or all gameplay on those platforms. The later access/circulation prototypes and player-position performance candidate are outside both workflow revisions. No branch, PR, issue, tag or public release was created for these checks.

## Workplace and input follow-up

[Run 51100802635](https://github.com/yeager/harbortownrollabout/actions/runs/51100802635) completed successfully on exact `8e4b1a38`: export/gameplay, Linux, Windows, Intel macOS and Apple Silicon macOS jobs passed. The release job skipped. This adds native packaging/startup evidence for the published position guard, puddle asset and workplace selections; it does not cover later wheel/DLSS changes or downloaded archive-byte inspection.

The local exact-8e Linux export was independently checked against all 7,230 tracked Git blobs, then passed actual graphical release startup and workplace selection through the pinned editor against its PCK. Its 4,400 resource paths have no development-source, original-photo or private-key filename matches. Official pinned DLSS runtime, license and provenance were staged beside the executable and all payload digests were recorded. `latest-verified-linux` now points to that local export; its BUILD-INFO names the exact revision.

[Run 51112037396](https://github.com/yeager/harbortownrollabout/actions/runs/51112037396) is separately dispatched for exact `cd991620` wheel and DLSS quality changes, with empty release inputs. It was confirmed in progress; no result is claimed here yet.
