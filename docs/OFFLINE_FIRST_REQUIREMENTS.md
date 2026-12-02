# Offline-First Port Requirements

Status: proposed project requirements
Target: Marvel's Spider-Man: Miles Morales (Windows PC release) → native iPadOS app
Target device: iPad Air 7 (M3), iPadOS 27.2.1

## Product decision

The target is a **locally executed, offline-first single-player app**. The iPad must run the game's logic and render frames locally. Cloud gaming, remote desktop streaming, and server-side rendering are explicitly out of scope.

The goal is to play the single-player experience without an internet connection after any legitimate installation, download, update, or publisher-required activation steps.

This is a target requirement, not a verified capability. It can only be marked complete after dependency analysis and airplane-mode testing.

## In scope

- Single-player campaign and locally executable gameplay
- Local rendering on the iPad GPU
- Local audio
- Local save data, subject to iPadOS sandbox rules
- Touch and supported external-controller input
- Local settings and graphics configuration
- Required game assets stored on the device

## Out of scope

- Cloud gaming and video-streamed gameplay
- Online multiplayer and online-only game modes
- Cloud saves and cross-device synchronization
- Optional telemetry and analytics that are not required for legitimate operation
- Optional online services that can be cleanly separated from the single-player game

## Non-negotiable legal and technical boundaries

- Use executable files and assets from a legitimate copy of the game.
- Do not bypass DRM, ownership checks, publisher authentication, or licensing restrictions.
- Do not remove a network dependency until its purpose is understood. Some checks may be required for legitimate activation or game operation.
- Do not assume that deleting online code makes the game offline-capable.
- Do not upload proprietary executables, assets, decrypted files, generated game code, certificates, or private keys to the public repository.

If the legitimate PC release requires online authentication at launch, the project must document that limitation rather than circumvent it.

## Network dependency audit

Every network-related dependency must be classified before removal:

| Category | Intended handling |
|---|---|
| Cloud game streaming / remote rendering | Exclude entirely |
| Multiplayer / online-only modes | Exclude from the target app where separable |
| Telemetry / analytics | Disable only where optional and legally/technically separable |
| Cloud saves / sync | Replace with local saves if feasible |
| Store / ownership / DRM checks | Preserve legitimate requirements; never bypass |
| First-run activation / entitlement | Document whether internet is required and when |
| Patch / update delivery | Not required during gameplay; updates may require internet |
| Game content downloaded on demand | Determine whether all required content can be installed locally |
| Crash reporting / diagnostics upload | Keep local diagnostics; optional upload is out of scope |

## Offline acceptance tests

The offline requirement is not complete until all applicable tests pass:

1. Install and complete any legitimate first-run setup or activation.
2. Download and install all required game content.
3. Restart the iPad and launch the app in Airplane Mode.
4. Start a new single-player session and load an existing local save.
5. Play through representative campaign sections without network access.
6. Verify combat, traversal, audio, menus, pause/resume, and controller/touch input.
7. Save, force-quit, relaunch, and load progress while still offline.
8. Check logs for unexpected network requests, repeated timeouts, or blocked progression.
9. Confirm that no gameplay frame is streamed from a remote server.

Record test device, OS version, app build, test section, duration, frame rate, memory pressure, and any failure.

## Performance and reliability targets

- First milestone: stable frame pacing at a 30 FPS target in a small native rendering prototype.
- This is a prototype target only, not a promise that the full game can sustain 30 FPS.
- Measure GPU time, CPU time, memory use, thermal state, and frame pacing on the actual iPad.
- Full-game performance must be assessed only after the CPU/runtime and graphics paths are functional.

## Architecture implications

Offline play does not remove the main porting work. The project still needs:

1. x86-64 executable analysis and a viable ARM64 execution/recompilation strategy.
2. Windows API compatibility for the game functions actually used.
3. A proven DirectX 12-to-Metal graphics strategy.
4. Local asset loading and streaming that fit iPadOS memory and storage constraints.
5. Local save storage, input, audio, and lifecycle integration.
6. An iPadOS app target, signing, and on-device validation.

Networking should be isolated behind a small compatibility boundary where possible, so optional online services can be omitted without damaging local single-player systems.

## Definition of done

The offline-first requirement is met only when the installed app launches and supports representative single-player gameplay, saving, quitting, and loading in Airplane Mode, with no cloud-rendered video and no bypass of legitimate ownership or activation checks.
