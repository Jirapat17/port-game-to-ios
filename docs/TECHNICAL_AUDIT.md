# Technical Audit — Port Game To iOS

## Project goal

Investigate and develop a native iPadOS port of Marvel's Spider-Man: Miles Morales (PC version) for Apple Silicon iPad, without using a PC-game emulator.

The current development environment is an iPad Air 7 (M3) running iPadOS 27.2.1. The planned workflow is GitHub + Codemagic. No Mac is currently available, and Apple Developer Program membership has not yet been obtained.

## Current status

- [x] GitHub repository created
- [x] Initial candidate recompiler identified
- [ ] Exact PC game executable and data obtained from a legitimate copy
- [ ] Recompiler instruction-set compatibility verified against the game binary
- [ ] iPadOS host application created
- [ ] Windows API compatibility layer assessed
- [ ] DirectX 12 to Metal rendering strategy implemented
- [ ] Audio, input, filesystem, threading, and memory behavior validated
- [ ] Codemagic build and signing configured
- [ ] On-device game testing

## Candidate: Recomp-Framework

Upstream: https://github.com/NightSightProductions/Recomp-Framework

The project is a static recompiler for Windows x86-64 PE executables and DLLs. Its general pipeline translates supported x86-64 functions into C, then compiles and links the result for ARM64 with a runtime and platform layer.

### Potentially reusable concepts or modules

- x86-64 instruction decoding and translation pipeline, subject to instruction coverage
- ARM64 compilation/linking workflow
- Runtime organization and native function replacement concepts
- Patch and game-specific integration architecture
- Tests and tooling that are independent of macOS

### Known blockers and required investigation

- The upstream project is primarily designed for Apple Silicon macOS, not iPadOS.
- Its documented graphics/platform paths are not a ready-made DirectX 12 to Metal implementation.
- The documented translator coverage does not include AVX and has gaps such as some SSE4.2 instructions. The target game's actual instruction usage must be measured before selecting this as a base.
- Windows API compatibility must be adapted to iPadOS constraints.
- A new iPadOS application host, lifecycle handling, input, audio, filesystem access, memory management, and signing workflow are required.

## Preliminary architecture

1. **Recompiler** — inspect and test the upstream translator against the exact game executable; extend or replace unsupported instruction handling where feasible.
2. **Runtime** — provide the translated code with the required CPU/runtime services and native replacements.
3. **Platform compatibility** — implement only the Windows APIs actually required by the game.
4. **Graphics** — investigate a DirectX 12-to-Metal strategy. Do not assume Vulkan/OpenGL or a D3D12 translation layer solves this.
5. **iPadOS host** — create the native app shell, resource loading, lifecycle, controller/touch input, audio, and diagnostics.
6. **Build pipeline** — use Codemagic for cloud iOS builds once a valid Xcode project exists.

## Initial compatibility decision

Recomp-Framework is a research candidate, not a drop-in port. Do not import or fork the entire project until its translator coverage, platform dependencies, and license obligations have been audited.

## Legal and asset handling

Use game executable and data files from a legitimate copy. Do not commit proprietary game binaries, game assets, decrypted content, signing certificates, or private keys to this public repository. Keep third-party notices and comply with each dependency's license.

## Next engineering tasks

1. Inspect upstream source layout, build scripts, dependencies, and per-component licenses.
2. Identify the exact executable format and required CPU instruction set when the game binary is available.
3. Prototype a minimal iPadOS Metal application independently of the game.
4. Write a compatibility matrix before porting runtime or graphics modules.
