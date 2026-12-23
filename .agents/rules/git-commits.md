---
description: Atomic Conventional Commits standard and manual-push policy for Sheaf.
---

# Git Commit & Branching Policy

## Atomic Conventional Commits
- **Never stack unrelated changes into one commit.** Each commit must represent one coherent logical unit (e.g., one core module + its tests, one component group, one feature screen flow, or one documentation guide).
- Follow **Conventional Commits** strictly:
  - Format: `<type>(<scope>): <imperative lowercase summary>`
  - Allowed types: `feat`, `fix`, `test`, `refactor`, `docs`, `style`, `chore`, `perf`
  - Examples:
    - `feat(core): add page geometry math and custom size validator`
    - `test(core): cover 30-day Recently Deleted expiry and restore conflicts`
    - `feat(ui): slice ScanFAB and FloatingToolbar liquid glass components`
    - `fix(crop): clamp loupe offset within iPhone 11 safe area`
    - `chore(agents): add Figma slicing skill and stage verification workflow`
- Keep subject lines ≤ 72 characters with no trailing period.

## Branching & Manual Push Policy
- Feature/stage work may be committed on stage branches (e.g., `stage/2-sheaf-core`) or merged cleanly into `main` locally once verified.
- **NEVER run `git push`.** The user reviews commit history and runs `git push` manually.
- Before every commit, check `git status` and `git diff --cached` to confirm no secrets (`Config/Secrets.plist`), build artifacts (`.build/`, `.xtool/`, `*.ipa`), or unrelated files are staged.
