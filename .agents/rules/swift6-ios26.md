---
description: Swift 6 concurrency, iOS 26 Liquid Glass HIG, VisionKit trade-offs, and storage architecture rules for Sheaf.
---

# Swift 6 & iOS 26 Architecture Rules

## Language & Concurrency
- Target **Swift 6** language mode with strict concurrency checking enabled.
- All domain value types in `SheafCore` must conform to `Sendable` (and `Codable`, `Hashable`, `Identifiable` where appropriate).
- UI view models and Observable state in `SheafUI` must be `@MainActor @Observable`.
- Avoid `nonisolated(unsafe)` and force-unwraps (`!`) in production code; propagate typed errors.

## Target Platform & Footprint
- Target **iPhone 11 (`414 × 896 pt`, `@2x`, notched display)** running **iOS 26+**.
- Keep third-party dependencies strictly limited to **`GoogleSignIn-iOS`** (Stage 7). Do not add SwiftUI helper libraries, database wrappers, or Google's generated Drive API client.
- **No database (Core Data / SQLite / SwiftData):** the filesystem (`Documents/` exposed via `UIFileSharingEnabled = YES` and `LSSupportsOpeningDocumentsInPlace = YES`) is the single source of truth for PDFs and folders.

## VisionKit & Originals Contract (Critical)
- **Camera (`VNDocumentCameraViewController`):** Always batch mode; returns already-cropped images. Save full-resolution cropped copies in the hidden originals folder so color mode, rotation, page size, and Regular ↔ High re-renders stay lossless. Re-cropping camera pages trims inward only (display the Figma note: `"Camera scans can be trimmed further"`).
- **Gallery (`PhotosPicker`):** Store the full original photo in the hidden originals folder so full re-cropping works anytime.
- **External Imported PDFs:** No source image exists — disable Re-crop and Color Mode controls and show the Figma banner/tooltip explaining why.

## Google Drive One-Way Mirror Contract
- Off by default; personal Gmail with `https://www.googleapis.com/auth/drive.file` scope.
- New PDFs, renames, folder moves, and page edits update Drive; **deleting a file or folder on iPhone NEVER deletes it on Google Drive.**
- Use direct Google Drive REST API v3 over `URLSession` (multipart + resumable + background upload sessions).

## iOS 26 Native UI & Liquid Glass
- Use native SwiftUI navigation (`NavigationStack`), sheets, alerts, context menus, and iOS 26 Liquid Glass materials (`glass/regular`, `glass/tinted`, `glass/thin` via `SheafGlass`).
- Keep touch targets ≥ 44×44 pt, pixel-snap `@2x` dimensions (`0.5 pt` hairlines), and preserve pure white (`#FFFFFF`) document page thumbnails in both Light and Dark modes.
