---
description: Root engineering, Figma-slicing, testing, and git rules for Sheaf (iPhone 11 · iOS 26).
---

# Sheaf — Project Agent Instructions

Sheaf is an open-source (MIT), minimal native iOS 26 PDF document scanner for **iPhone 11** (`414 × 896 pt`, `@2x`), built on **Ubuntu 24.04** with **Swift 6 + SwiftUI + xtool** and zero CI/CD.

## Canonical Sources of Truth
- **Product & Architecture Requirements:** `docs/sheaf_requirements.md`
- **Design System & Screen Specs:** `docs/sheaf_figma_design_prompt.md`
- **Live Figma File:** `WttmXZmLtatf7FcpkqUyip` (`00 Cover` `0:1`, `01 Foundations` `2:2`, `02 Components` `2:3`, `03 Screens: Light` `2:4`, `04 Screens: Dark` `2:5`, `05 System UI References` `2:6`, `06 Prototype` `2:7`)
- **Base Bundle ID:** `io.github.hanif-page.sheaf`
- **Git Remote:** `https://github.com/hanif-page/sheaf.git`

## Non-Negotiable Project Rules
1. **Two-Tier Isolation (`SheafCore` vs `SheafUI`):**
   - `Sources/SheafCore/` MUST stay 100% pure Swift + `Foundation` (no `UIKit`, `SwiftUI`, `VisionKit`, `PDFKit`, or `CoreImage`) so `swift test` runs fast on Ubuntu 24.04 Linux.
   - `Sources/SheafUI/` and `Sources/SheafApp/` contain all iOS 26 SwiftUI views and Apple framework bridges (`#if canImport(UIKit)` / iOS target).
2. **Figma-First Frontend Slicing:**
   - Never invent UI layout, colors, spacing, or copy from memory. Slice directly from Figma file `WttmXZmLtatf7FcpkqUyip` using the `sheaf-figma-slice` skill alongside `figma-design-to-code` and `figma-swiftui`.
3. **No CI/CD — Local Testing Only:**
   - Do not add `.github/workflows/` or CI pipelines. Verify `SheafCore` with `swift test` on Ubuntu and iOS targets with `xtool build` / `xtool dev` on the physical iPhone 11.
4. **Conscious Manual Host Installs:**
   - Never silently install system packages (`apt`), `swiftly`, `xtool`, or Apple SDKs. Provide explicit terminal commands for the user to run themselves.
5. **Atomic Conventional Commits — Never Auto-Push:**
   - Make small, logical commits using Conventional Commits (`feat:`, `fix:`, `test:`, `refactor:`, `docs:`, `style:`, `chore:`). Never stack unrelated features into one commit.
   - **Never run `git push`** — the user pushes manually after reviewing commits.
6. **Zero Secret Leaks:**
   - Never commit `Config/Secrets.plist`, OAuth Client IDs, certificates, or provisioning profiles. Only `Config/Secrets.example.plist` is tracked.

## Detailed Rules & Skills
- Rules: `.agents/rules/swift6-ios26.md`, `.agents/rules/figma-slicing.md`, `.agents/rules/testing-gates.md`, `.agents/rules/git-commits.md`
- Skills: `.agents/skills/sheaf-figma-slice/SKILL.md`, `.agents/skills/sheaf-core-tdd/SKILL.md`, `.agents/skills/sheaf-commit-gate/SKILL.md`
- Orchestrator Workflows (`run_workflow`): `.agents/workflows/`
