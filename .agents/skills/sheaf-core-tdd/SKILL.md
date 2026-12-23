---
name: sheaf-core-tdd
description: >-
  Runs the Linux-native Swift 6 TDD loop for Sources/SheafCore/ and
  Tests/SheafCoreTests/ on Ubuntu 24.04. Use whenever adding, refactoring, or
  fixing domain logic, storage, PDF math, split/merge planners, or sync state.
---

# SheafCore Linux TDD Workflow

## Principles
- `Sources/SheafCore/` MUST compile and pass tests on **Ubuntu 24.04 Linux** with zero Apple UIKit/SwiftUI/VisionKit/PDFKit imports.
- Use **Swift Testing** (`import Testing`, `@Suite`, `@Test`, `#expect`, `#require`).

## Steps
1. **Define contract & types first:** Create or update `Sendable` models/protocols in `Sources/SheafCore/`.
2. **Write failing unit tests:** Add focused test suites in `Tests/SheafCoreTests/` covering happy paths, edge cases, and error paths:
   - Filename validation (empty, duplicate, `/` and `:`, whitespace)
   - Page size geometry (A4/Letter/Legal/A5/A3/Original/Custom 50–600 mm bounds & aspect preservation)
   - Filesystem store (folders, external PDFs, nested search, sort with folders-on-top, 30-day Recently Deleted expiry & restore)
   - Page ops (reorder + undo, delete ≥1 page guard, camera vs gallery vs imported PDF capability matrix, split range overlap validation, merge planner)
   - Drive mirror sync (uploads/renames/moves enqueued; **local deletes NEVER enqueue Drive deletes**; cellular policy & retry queue persistence)
3. **Implement minimal clean Swift 6 code** to satisfy the tests.
4. **Run test gate:**
   ```bash
   swift test
   ```
5. **Check strictness:** Fix every compiler warning or Sendable diagnostic before committing.
