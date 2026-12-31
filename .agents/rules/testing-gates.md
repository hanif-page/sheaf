---
description: Closed-loop testing and verification gates for Sheaf (Local Ubuntu + GitHub Actions macOS Xcode/XCUITest + physical iPhone 11).
---

# Closed-Loop Testing & Verification Gates

Sheaf uses a **three-tier closed-loop verification architecture** with a **4-retry circuit breaker**:

## Tier 1: Local Ubuntu Gate (Seconds — Enforced by `.agents/hooks/stop_verify.py`)
- Every change under `Sources/SheafCore/` MUST include matching unit tests in `Tests/SheafCoreTests/` using **Swift Testing** (`import Testing`, `@Suite`, `@Test`, `#expect`).
- `swift test` must pass with zero compiler errors and zero Swift 6 concurrency warnings.
- `Sources/SheafCore/` must have zero Apple UI/media imports (`UIKit`, `SwiftUI`, `VisionKit`, `PDFKit`, `PhotosUI`, `CoreImage`).
- `Sources/SheafUI/` must have zero raw hex literals outside `SheafColors.swift` / `Assets.xcassets`.
- Use temporary directories (`FileManager.default.temporaryDirectory`) cleaned up in tests for all filesystem, Recently Deleted, and Originals store tests.
- Mock `DriveAPIClient` and reachability for sync engine tests; assert explicitly that local deletions NEVER emit Drive delete calls.
- When `xtool sdk status` reports an installed Darwin SDK, verify local cross-compilation cleanly.

## Tier 2: GitHub Actions Cloud CI Gate (Minutes — Self-Healed by `closed_loop_factory.py`)
- **`.github/workflows/ci-core-linux.yml` (`ubuntu-24.04`):** Runs Swift 6 `swift test`, pure-core isolation audit, plist validation, and secret leak checks.
- **`.github/workflows/ci-ios-macos.yml` (`macos-26`):** Generates ephemeral `Sheaf.xcodeproj` via `xcodegen` (`project.yml`), builds for iOS Simulator, and executes:
  - `SheafCoreTests` on iOS Simulator
  - **`SheafUITests` (XCUITest)** launching Sheaf with `--uitesting` (injecting deterministic mock VisionKit camera & Photos inputs so end-to-end UI flows run reliably without a physical camera sensor)
- If any CI job fails, `closed_loop_factory.py` downloads failure logs (`gh run view --log-failed`), dispatches a Fixer agent, re-verifies locally, commits `fix(ci): ...`, re-pushes `stage/*`, and retries up to **4 times** before escalating to the user.

## Tier 3: Physical iPhone 11 Hardware Smoke Gate
- Hardware-only flows (live VisionKit camera batch scan, real PhotosPicker + Loupe crop, iPhone **Files → On My iPhone → Sheaf** visibility, Share/AirDrop/Print, live Google Drive OAuth) are smoke-tested on the USB-paired iPhone 11 via `xtool dev` or SideStore unsigned `.ipa`.
