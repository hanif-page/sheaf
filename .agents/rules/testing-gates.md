---
description: Local testing and verification gates for Sheaf (Ubuntu Linux swift test + physical iPhone 11 via xtool, no CI/CD).
---

# Testing & Verification Gates

Sheaf intentionally uses **no CI/CD**. Correctness is guaranteed through strict local gates:

## Tier 1: `SheafCore` Unit & Integration Tests (Ubuntu 24.04)
- Every change under `Sources/SheafCore/` MUST include matching unit tests under `Tests/SheafCoreTests/` using **Swift Testing** (`import Testing`, `@Test`, `#expect`).
- Run `swift test` before every commit touching `SheafCore`. All tests must pass with zero compiler errors and zero Swift 6 concurrency warnings.
- Use temporary directories (`FileManager.default.temporaryDirectory`) cleaned up in tests for all filesystem, Recently Deleted, and Originals store tests — never write to the repo tree or user home directory.
- Mock `DriveAPIClient` and network reachability for all sync engine tests; assert explicitly that local deletions NEVER emit Drive delete calls.

## Tier 2: `SheafUI` & `SheafApp` Verification (`xtool` + Physical iPhone 11)
- After UI or iOS bridge changes (once Stage 1 toolchain is installed), verify compilation with `xtool build` (or `xtool dev` when the iPhone 11 is connected).
- Verify Light & Dark modes, `@2x` layout on `414 × 896 pt` notched screen, touch targets ≥ 44×44 pt, and Figma visual parity against `get_screenshot`.
- Hardware-dependent features (VisionKit camera batch scan, PhotosPicker + Vision edge detection + Loupe crop, Files app visibility, Share/AirDrop/Print, Google Drive upload) must be verified on the physical iPhone 11 using the stage checklist.
