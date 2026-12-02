# Recomp-Framework Source Review

Review date: 2026-12-02
Target: Marvel's Spider-Man: Miles Morales (Windows PC release) on iPadOS / Apple Silicon
Reviewed upstream revision: 80ab744ff1fbd67ff40676b4f6e212c41ff88e32

## Executive decision

**Do not fork Recomp-Framework as a ready-to-build iPadOS port.** Keep it as a candidate source for the x86-64 translator and PE analysis, while building a separate iPadOS host and graphics proof of concept.

The upstream project explicitly targets Apple Silicon macOS. Its documented build requirements include macOS 26 or newer and Xcode Command Line Tools. Its platform layer is implemented against macOS APIs such as Cocoa, AppKit, CoreAudio and Darwin. Those components are not interchangeable with UIKit/iPadOS.

The Steam store lists DirectX 12 as the PC game's required DirectX version. This confirms that graphics compatibility is a major workstream; it does not by itself prove which exact D3D12 features or code paths the game uses at runtime.

## Source files inspected

| Upstream path | Purpose | Port assessment |
|---|---|---|
| `tools/recomp64.py` | Win64 x86-64 instruction translation into C | Reuse as research/base only after ISA coverage tests |
| `tools/pe.py` | PE sections, imports, relocations and exception metadata | Potentially reusable with dependency and parser validation |
| `runtime/cpu.h` | Guest CPU state and vector register representation | Useful reference; audit memory model and compiler assumptions |
| `runtime/game.h` | Per-game runtime configuration | Adapt to a new iPadOS host interface |
| `template/game.c` | Example per-game configuration | Template only; not a game port |
| `template/Makefile`, `recomp.mk` | macOS build and packaging rules | Not directly reusable for an iOS app build |

## Translator compatibility

The upstream README documents support for:
- x86-64 general-purpose instructions
- MMX
- SSE through SSE4.1, including SSSE3 and POPCNT
- A subset of x87

Documented unsupported instructions include:
- AVX
- SSE4.2 string instructions

The project also notes that its differential fuzz test skips `rep` string instructions, AVX and x87. Therefore, a successful translation of a small executable or a successful app build would not establish compatibility with the full game.

### Required gate before adopting the translator

1. Obtain the exact executable and code-bearing DLLs from a legitimate game installation.
2. Inventory PE architecture, imports, sections, exception metadata and code-bearing modules.
3. Run a static instruction inventory over all executable sections and relevant DLLs.
4. Compare every encountered instruction form with translator support.
5. Build focused differential tests for unsupported or uncertain instruction forms.
6. Decide whether to extend this translator, replace parts of it, or choose another approach.

Do not estimate compatibility from the game's minimum CPU requirement alone.

## Platform and graphics gaps

### Windows API layer

The upstream runtime implements a large Windows API surface using macOS backends. The documented mappings include:
- kernel32 services through POSIX/Darwin
- user32 windows and messages through Cocoa
- XInput through GameController and CoreHaptics
- DirectInput through AppKit
- audio through CoreAudio
- networking through BSD sockets and NSURLSession

An iPadOS port needs a new UIKit-based application lifecycle, touch/controller input integration, audio/session handling, sandboxed file access, background/foreground behavior, memory-pressure handling and app termination handling. Existing AppKit/Cocoa code must not be assumed to compile or behave on iPadOS.

### Graphics

The upstream Windows target supports Vulkan or OpenGL on macOS. Its Vulkan route uses a bundled Mesa-based KosmicKrisp driver; the README describes macOS-specific integration and patches.

This is **not** a DirectX 12-to-Metal implementation. The Miles Morales PC store listing specifies DirectX 12. A graphics strategy must be researched and proven separately.

Potential research tracks:
1. Inspect the actual game's graphics API usage and D3D12 feature requirements.
2. Evaluate a D3D12 compatibility/translation implementation that can legally and technically run on iPadOS.
3. Evaluate whether a Vulkan-based intermediate path plus an iOS-capable Vulkan-to-Metal implementation is feasible. Do not assume the upstream macOS Mesa/KosmicKrisp packaging can be used on iPadOS.
4. If no suitable translation path exists, estimate the cost of implementing a game-specific D3D12-to-Metal layer. This may be a project-scale blocker.

## Build and signing

Upstream build rules use macOS-specific toolchain assumptions, including an arm64 macOS target and a macOS app bundle. They are not an Xcode iOS project and do not produce an IPA.

Codemagic may provide a cloud macOS/Xcode build machine, but it does not automatically convert a macOS Makefile project into an iPadOS app. A separate iOS app target, signing configuration, provisioning and device testing are required.

## Preliminary compatibility matrix

| Subsystem | Upstream status | iPadOS work |
|---|---|---|
| PE parsing | Present | Validate and reuse selectively |
| x86-64 to C translation | Present with ISA gaps | Measure game ISA; extend/test |
| ARM64 compilation | macOS build path | Adapt to iOS toolchain and constraints |
| Guest memory mapping | macOS assumptions | Reassess address-space and sandbox constraints |
| Windows API compatibility | macOS implementations | New iPadOS backends |
| D3D12 graphics | Not provided | Major independent research/prototype |
| Audio | CoreAudio macOS backend | iPadOS audio integration |
| Input | AppKit/GameController | UIKit + GameController |
| File access | macOS paths | iPadOS sandbox/document picker |
| App lifecycle | macOS app bundle | Native iPadOS host |
| IPA signing | Not provided | Xcode/Codemagic signing workflow |

## Recommended architecture

Keep the project modular rather than importing the full upstream runtime:

1. `recompiler/`: isolated translator and PE analysis experiments.
2. `runtime-core/`: guest CPU state, memory model, threading and synchronization, separated from platform APIs.
3. `platform-ios/`: UIKit lifecycle, input, audio, files and diagnostics.
4. `graphics/`: independent graphics compatibility experiments and D3D12 feature mapping.
5. `ios-app/`: minimal native iPadOS host and Metal validation app.
6. `ci/`: Codemagic workflow for an actual iOS project and signing.

## Immediate next milestone

**Milestone 0 — iPadOS native host proof of concept**

Before attempting to translate the game:
- create a minimal native iPadOS app project;
- initialize a Metal view and render a clear color/frame;
- verify app lifecycle and memory diagnostics on the iPad;
- establish a Codemagic build for the iOS target;
- document signing requirements and verify an installable development build when signing is available.

This milestone validates the device/build pipeline without depending on the game executable.

## Licensing and redistribution

The upstream Recomp-Framework repository declares MIT licensing. Preserve its copyright and license notice if code is reused, and audit bundled third-party components individually. Its LICENSE states that generated code from a game's executable must not be redistributed. Keep proprietary game executables, assets and generated game code out of this public repository.

## References

- Recomp-Framework: https://github.com/NightSightProductions/Recomp-Framework
- Reviewed revision: https://github.com/NightSightProductions/Recomp-Framework/tree/80ab744ff1fbd67ff40676b4f6e212c41ff88e32
- Miles Morales PC system requirements: https://store.steampowered.com/app/1817190/MARVEL/
