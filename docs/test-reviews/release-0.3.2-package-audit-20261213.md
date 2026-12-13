# Desktop release 0.3.2 audit — 2026-12-13

Status: preparation in progress; not published. All six desktop packages must pass native startup/content/checksum review before publication. Android/iPad signing remains deferred.

## Candidate source

Clean attached checkout: `codex/release-0.3.2`, based on `3343537da37d2ca51b572d7a7621c04ca8eb74ba`. Version is 0.3.2. The selected graphics/runtime changes are isolated from unrelated unfinished asset and native optimization experiments.

Godot-ng runtime source: `a1e61e9170d7ad3283da054b7c7618392f2b8b62`, `harbortown-4.8-stable-1`, based on official Godot4.8stable. [Portable engine run49146772670](https://github.com/yeager/godot-ng/actions/runs/49146772670) completed successfully. All four published engine asset digests/sizes match the locally reviewed files. Archive paths, member sets, CRCs, platform signatures, complete third-party notices and source provenance pass. Linux editor/debug/release maximumGLIBC is2.35; Mac ARM minimum13.0 /Intel11.0 confirmed in actual Mach-O load commands. Matched editor/templates are installed and the game lock matches the template receipt.

## Completed preflight

- Fresh import of the exact selected source passes with installed RC2 build 4. This is a source-isolation check, not stable engine acceptance.
- Five graphics scenarios pass (DLSS, scaling, modern options, VRS, graphics quality).
- Full settings localization passes all seven languages; six catalogs pass 1,075 translated messages each.
- Seventeen Python installer/runtime tests pass. Staged diff has no whitespace errors.
- Mobile signing-team configuration removed from the candidate's export presets. No signing keys are used for this desktop release; Mac applications use ad-hoc signing.

## Stable editor check

The successful editor job artifact was downloaded from the exact native run. Its ELF header, source build identity `4.8.stable_harbortown1.harbortown.a1e61e917` and pinned NVIDIA runtime/provenance pass local checks. The five graphics scenarios and full settings localization pass again with that actual stable editor. A graphical clean-source city run on RADV Renoir passes native/FSR1/FSR2 at 1280×720; all three saved images were inspected without obvious new full-screen color corruption in this limited view. This is not a Windows/RTX, HDR-display or broad motion-quality acceptance claim.

Raw logs/images are under `~/.cache/harbortown-tests/engine-stable1-review/game-clean-stable-*`. Complete matched template archive review and default installation subsequently passed with the portable build.

## Full source scenario gate

All 109 scenarios extracted from the candidate's actual package workflow pass with the source-matched stable editor. The completed exit status, unique scenario names, exact expected coverage and absence of logged script/native errors were verified. This includes the gameplay, vehicle/jobs, save/resume, weather, tram/traffic and graphics scenarios; it does not replace final packaged installation/native platform checks. Raw evidence: `~/.cache/harbortown-tests/release-0.3.2-review/source-scenario-{preflight.log,summary.json}`.

The DEB directory-tree packaging change was also exercised using pinned nFPM 2.43.4 and a disposable synthetic payload. The extracted executable retains mode 0755, sidecar runtime/notices are retained and the launcher remains a symlink. No synthetic package is published. A separate actual PCK containing a forbidden Blender-source path was rejected by the resource-pack policy checker.

Mac deployment flags in the pinned native source set Apple Silicon to 13.0 and Intel to 11.0, confirmed in the earlier same-configuration Mach-O artifacts. The README/0.3.2 notes now state those distinct requirements, and packaging normalizes each thin app's global minimum from Godot's architecture-specific plist before signing. Final native checks and the archive inspector verify these metadata.

## Linux ABI correction

Both the original stable editor and actual Linux release template reference nonweak GLIBC 2.38 functions despite the package minimum of 2.34. Those binaries are not publish candidates for this game release. A new [portable engine run 49146772670](https://github.com/yeager/godot-ng/actions/runs/49146772670) rebuilds the same runtime source on Ubuntu 22.04 and reuses only verified same-source Windows/macOS jobs. The workflow adds a maximum GLIBC 2.35 gate and source/job/provenance checks. Inspect the replacement archive and update declared dependencies to its actual minimum before committing the game lock. Earlier stable-editor tests remain scoped to source/API/visual behavior, not Linux portability.

## Required remaining evidence

- Reviewed and installed stable editor/templates, exact hashes/source identity and complete third-party notices.
- Matched stable-engine scenarios and actual graphical city inspection.
- Reviewed source diff/file list, staged and outgoing secret scans, committed source and main push.
- Successful game package workflow: gameplay gate, tablet layouts, Windows installer startup, both mounted Mac app startups/signatures/architectures, Ubuntu 22.04 DEB/portable and Fedora RPM install/start checks.
- Six final artifact checksums and content lists; identical cross-platform resource pack and forbidden/private/source-file audit.
- English release notes/public release, then exact DEB/RPM copies and signed APT/RPM public indexes verified.

Known hardware limits remain explicit in the release notes: automated native startup is not Windows RTX gameplay, real HDR display, VRS quality/performance or Apple MetalFX validation.

## Final traffic integration gate

The candidate additionally includes the previously verified shared avenue/standing-post/turn-footprint collision correction and unchanged-pose traffic guards. Dedicated moving-route, bumper/post stop-and-release, turn-body, emergency, queue, tram and scooter scenarios pass. Final full coverage is111scenarios on the installed portable stable engine. Its first pass identified timetable/wheel fixtures which froze independent city traffic or trains; those fixtures now isolate timetable traffic or advance trains alongside city cars. The wheel test still requires every city/boulevard vehicle to move and every pivot to follow signed travel; indicator/cancellation assertions remain. Final results and native package review pending.
