---
name: sheaf-commit-gate
description: >-
  Verifies test status, secret safety, and diff boundaries, then creates atomic
  Conventional Commits locally (and optionally pushes only stage/* or factory/*
  branches for CI, never main). Use before finishing any task or stage.
---

# Sheaf Atomic Commit Gate

## Pre-Commit Checklist
1. **Inspect working tree:** Run `git status` and review modified/untracked files.
2. **Secret & artifact guard:** Confirm NONE of the following are staged or tracked:
   - `Config/Secrets.plist`, `GoogleService-Info.plist`, `.env*`
   - `.build/`, `.xtool/`, `*.xcodeproj/`, `*.ipa`, `*.mobileprovision`, `*.p12`, `*.xip`
   - Real OAuth Client IDs (only `REPLACE_WITH_YOUR_IOS_OAUTH_CLIENT_ID` placeholder is allowed in `Config/Secrets.example.plist`).
3. **Test gate:** If `Sources/SheafCore/` or `Tests/SheafCoreTests/` changed, verify `swift test` passes with exit code 0.
4. **Split into atomic commits:** Stage only files belonging to one logical unit using explicit `git add <paths>`.
5. **Commit with Conventional Commit format:**
   - `<type>(<scope>): <imperative lowercase summary>` (≤ 72 chars, no trailing period)
   - Types: `feat`, `fix`, `test`, `refactor`, `docs`, `style`, `chore`, `perf`, `ci`
6. **Branch push boundary:**
   - If working on a `stage/*` or `factory/*` branch inside the closed-loop factory, pushing non-force to `origin <branch>` is permitted to trigger GitHub Actions CI.
   - **NEVER push directly to `main` or force-push.** Report created commit SHAs (`git log --oneline -n <k>`) and PR URL (if opened) to the user.
