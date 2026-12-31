---
description: Root engineering, Figma-slicing, closed-loop testing, CI/CD, and git rules for Sheaf (iPhone 11 · iOS 26).
---

# Sheaf — Project Agent Instructions

Sheaf is an open-source (MIT), minimal native iOS 26 PDF document scanner for **iPhone 11** (`414 × 896 pt`, `@2x`), built on **Ubuntu 24.04** with **Swift 6 + SwiftUI + xtool** and verified by a **Closed-Loop Software Factory** (local Antigravity hooks + GitHub Actions Linux/macOS CI + physical iPhone 11).

## Canonical Sources of Truth
- **Product & Architecture Requirements:** `docs/sheaf_requirements.md`
- **Design System & Screen Specs:** `docs/sheaf_figma_design_prompt.md`
- **Live Figma File:** `WttmXZmLtatf7FcpkqUyip` (`00 Cover` `0:1`, `01 Foundations` `2:2`, `02 Components` `2:3`, `03 Screens: Light` `2:4`, `04 Screens: Dark` `2:5`, `05 System UI References` `2:6`, `06 Prototype` `2:7`)
- **Base Bundle ID:** `io.github.hanif-page.sheaf`
- **Git Remote:** `https://github.com/hanif-page/sheaf.git`

## Non-Negotiable Project Rules
1. **Two-Tier Isolation (`SheafCore` vs `SheafUI`):**
   - `Sources/SheafCore/` MUST stay 100% pure Swift + `Foundation` (no `UIKit`, `SwiftUI`, `VisionKit`, `PDFKit`, `PhotosUI`, or `CoreImage`) so `swift test` runs fast on Ubuntu 24.04 Linux and in Linux CI.
   - `Sources/SheafUI/` and `Sources/SheafApp/` contain all iOS 26 SwiftUI views and Apple framework bridges (`#if os(iOS)`).
2. **Figma-First Frontend Slicing:**
   - Never invent UI layout, colors, spacing, or copy from memory. Slice directly from Figma file `WttmXZmLtatf7FcpkqUyip` using `sheaf-figma-slice` alongside `figma-design-to-code` and `figma-swiftui`.
3. **Closed-Loop Self-Healing Verification (4-Retry Circuit Breaker):**
   - Local gate (`.agents/hooks.json` `Stop` hook): verifies `swift test`, pure-core isolation, and token hygiene before ending any code-editing turn (max 4 auto-fix retries).
   - Cloud CI gate (`.github/workflows/` + `.agents/workflows/closed_loop_factory.py`): runs Ubuntu `SheafCore` tests and `macos-26` Xcode iOS Simulator unit tests + **XCUITest** (`project.yml`). Failed CI logs are pulled via `gh run view --log-failed` and auto-fixed up to 4 retries before escalating to the user.
4. **Atomic Conventional Commits & Strict `main` Protection:**
   - Make small, logical commits using Conventional Commits (`feat:`, `fix:`, `test:`, `refactor:`, `docs:`, `style:`, `chore:`). Never stack unrelated features into one commit.
   - Agents may auto-push **ONLY** to `stage/*` and `factory/*` branches to trigger GitHub Actions CI.
   - **NEVER push to `main` or force-push** (enforced by `.agents/hooks/pre_tool_guard.py`). Open a PR to `main` for the user to review and merge manually.
5. **Zero Secret Leaks:**
   - Never write, stage, or commit `Config/Secrets.plist`, OAuth Client IDs, certificates, or provisioning profiles (enforced by `pre_tool_guard.py` + `.gitignore` + CI). Only `Config/Secrets.example.plist` is tracked.
6. **Clean User-Space Tooling:**
   - Keep locally installed tools (`swiftly`, `xtool`, `gh`) cleanly removable under `~/.local/`. Never run `sudo` silently; provide explicit commands when root privileges or interactive logins are needed.

## Detailed Rules, Hooks, Skills & Workflows
- Rules: `.agents/rules/swift6-ios26.md`, `.agents/rules/figma-slicing.md`, `.agents/rules/testing-gates.md`, `.agents/rules/git-commits.md`
- Hooks: `.agents/hooks.json` (`pre_tool_guard.py`, `stop_verify.py`)
- Skills: `.agents/skills/sheaf-figma-slice/SKILL.md`, `.agents/skills/sheaf-core-tdd/SKILL.md`, `.agents/skills/sheaf-commit-gate/SKILL.md`
- Orchestrator Workflows (`run_workflow`): `.agents/workflows/closed_loop_factory.py`, `slice_components.py`, `slice_screens.py`, `verify_stage.py`
