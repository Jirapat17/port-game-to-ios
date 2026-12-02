# Native iPadOS Host Scaffold

This folder contains the first native application-shell milestone for Port Game To iOS.

## Current scope

- SwiftUI application entry point.
- MetalKit view hosted directly by UIKit/SwiftUI.
- Local Metal command queue and drawable presentation loop.
- 30 FPS initial target for the host smoke test.
- No network client, cloud-streaming code, multiplayer, telemetry, or game assets.

## Important status

This is an application-shell scaffold, not a playable Miles Morales port. It does not contain the game executable, assets, x86-64 recompiler, Windows API compatibility layer, or DirectX 12-to-Metal renderer.

## Add to an Xcode project

Create an iOS/iPadOS App project with SwiftUI lifecycle and include:

- `PortGame/PortGameApp.swift`
- `PortGame/MetalGameView.swift`
- `PortGame/MetalRenderer.swift`

Set the deployment target to iOS 17 or later. Ensure the Swift files are included in the app target. Build and run on a physical iPad to verify Metal device creation and frame presentation.

## Offline policy

The host itself makes no network requests. This does not establish that the eventual game can run offline: game licensing, first-run activation, asset delivery, and any required services must be audited separately. Do not bypass DRM or ownership checks.
