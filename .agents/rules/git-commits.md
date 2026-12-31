---
description: Atomic Conventional Commits, stage/* auto-push, and strict main-branch protection rules for Sheaf.
---

# Git Commit, Branching & Factory Push Policy

## Atomic Conventional Commits
- **Never stack unrelated changes into one commit.** Each commit must represent one coherent logical unit (e.g., one core module + its tests, one component shard, one feature screen flow, one CI workflow, or one setup guide).
- Follow **Conventional Commits** strictly:
  - Format: `<type>(<scope>): <imperative lowercase summary>`
  - Allowed types: `feat`, `fix`, `test`, `refactor`, `docs`, `style`, `chore`, `perf`, `ci`
  - Examples:
    - `feat(core): add page geometry math and custom size validator`
    - `ci(ios): add macOS 26 XcodeGen and XCUITest workflow`
    - `fix(ci): resolve iOS 26 Sendable warning in DocumentRow`
    - `chore(hooks): add PreToolUse safety guard and Stop closed-loop gate`
- Keep subject lines ≤ 72 characters with no trailing period.

## Branching & Auto-Push Policy (Enforced by `.agents/hooks/pre_tool_guard.py`)
- **Feature / Stage branches (`stage/*`, `factory/*`):** Agents may commit atomically and run `git push -u origin stage/<name>` (non-force) so GitHub Actions Linux + macOS CI runs automatically as part of the closed-loop factory.
- **`main` branch (STRICTLY PROTECTED):**
  - **NEVER run `git push` to `main` or `master`.**
  - **NEVER run `git push --force` / `-f` / `--force-with-lease`.**
  - Once a `stage/*` branch is green on both local tests and GitHub Actions CI, open or update a Pull Request into `main` (`gh pr create`) for the user to review and merge manually.
- Before every commit, check `git status` and `git diff --cached` to confirm no secrets (`Config/Secrets.plist`), build artifacts (`.build/`, `.xtool/`, `*.xcodeproj`, `*.ipa`), or unrelated files are staged.
