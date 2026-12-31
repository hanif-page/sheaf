"""Closed-Loop Software Factory Orchestrator for Sheaf (`run_workflow`).

Runs the complete self-healing factory cycle for any stage:
  1. Prepare `stage/*` or `factory/*` branch (never pushes `main`).
  2. Fan out independent builder/slicer tasks in parallel.
  3. Local self-healing loop (max 4 retries): `swift test` + isolation/hex/secret checks.
  4. Atomic Conventional Commits + push `stage/*` to trigger GitHub Actions.
  5. Cloud CI self-healing loop (max 4 retries): watch Ubuntu + macOS Xcode/XCUITest
     runs via `gh`, fetch failed logs, auto-fix, re-test, commit `fix(ci): ...`, re-push.
  6. Open or update a Pull Request into `main` for manual user review and merge.

Example invocation:
  run_workflow(
      ScriptPath=".agents/workflows/closed_loop_factory.py",
      Args={
          "stage_name": "Stage 2: SheafCore",
          "branch": "stage/2-sheaf-core",
          "tasks": [
              {"name": "core-models", "owned_paths": "Sources/SheafCore/Models/ Tests/SheafCoreTests/ModelsTests.swift", "prompt": "..."},
          ],
          "run_ci": True,
      },
      Description="Run closed-loop software factory for Stage 2",
  )
"""

stage_name = args.get("stage_name", "Sheaf Stage")
branch = args.get("branch", "")
tasks = args.get("tasks", [])
max_local_retries = int(args.get("max_local_retries", 4))
max_ci_retries = int(args.get("max_ci_retries", 4))
run_ci = bool(args.get("run_ci", True))

if not branch or not (branch.startswith("stage/") or branch.startswith("factory/")):
    raise ValueError("`branch` must start with `stage/` or `factory/` (never `main`).")
if not tasks:
    raise ValueError("Provide a non-empty `tasks` list of {name, owned_paths, prompt}.")

TASK_SCHEMA = {
    "type": "object",
    "properties": {
        "task": {"type": "string"},
        "files_touched": {"type": "array", "items": {"type": "string"}},
        "summary": {"type": "string"},
    },
    "required": ["task", "files_touched", "summary"],
}

VERIFY_SCHEMA = {
    "type": "object",
    "properties": {
        "passed": {"type": "boolean"},
        "errors": {"type": "string"},
        "summary": {"type": "string"},
    },
    "required": ["passed", "errors", "summary"],
}

CI_SCHEMA = {
    "type": "object",
    "properties": {
        "status": {"type": "string", "enum": ["passed", "failed", "skipped_unauthenticated"]},
        "failed_run_ids": {"type": "array", "items": {"type": "string"}},
        "failure_logs": {"type": "string"},
        "summary": {"type": "string"},
    },
    "required": ["status", "failed_run_ids", "failure_logs", "summary"],
}

# --- Phase 1: Prepare stage branch ---
phase(f"1. Prepare Branch ({branch})")
prep = await agent(
    prompt=(
        f"Ensure the git repository is checked out on branch `{branch}` (create from current HEAD if it does not exist). "
        f"Do NOT push or touch `main`. Report current branch and git status."
    ),
    schema={"type": "string"},
    role="Branch Prep",
    model="flash",
    workspace="inherit",
)
log("Branch prep:", prep)

# --- Phase 2: Parallel Build / Slice ---
phase(f"2. Parallel Build ({stage_name})")
build_results = await parallel(
    tasks,
    lambda t: agent(
        prompt=(
            f"You own task `{t['name']}` for {stage_name}.\n"
            f"Owned paths (ONLY edit/create inside these paths): {t['owned_paths']}\n\n"
            f"Instructions:\n{t['prompt']}\n\n"
            f"Rules:\n"
            f"- Follow `AGENTS.md` and `.agents/rules/` strictly.\n"
            f"- Do NOT run `git commit` or `git push` (handled in Phase 4).\n"
            f"- Return the exact list of files created/modified."
        ),
        schema=TASK_SCHEMA,
        role=f"Build {t['name']}",
        workspace="inherit",
    ),
)
for br in build_results:
    log(f"[built] {br['task']}: {len(br['files_touched'])} file(s) — {br['summary']}")

# --- Phase 3: Local Self-Healing Loop (max 4 retries) ---
phase(f"3. Local Verification & Self-Heal (max {max_local_retries} retries)")
local_passed = False
last_local_errors = ""

for attempt in range(1, max_local_retries + 2):
    check = await agent(
        prompt=(
            "Run Sheaf local verification gates:\n"
            "1. Source `$HOME/.local/share/swiftly/env.sh` and run `swift test`.\n"
            "2. Check `Sources/SheafCore/` has zero imports of UIKit, SwiftUI, VisionKit, PDFKit, PhotosUI, or CoreImage.\n"
            "3. Check `Sources/SheafUI/` has zero raw hex color literals outside `SheafColors.swift`.\n"
            "4. Check no secrets (`Config/Secrets.plist` or real Google OAuth IDs) exist in tracked/modified files.\n"
            "Return passed=true only if ALL checks succeed with zero errors."
        ),
        schema=VERIFY_SCHEMA,
        role=f"Local Verify #{attempt}",
        model="flash",
        workspace="inherit",
    )
    log(f"[local #{attempt}] passed={check['passed']} — {check['summary']}")
    if check["passed"]:
        local_passed = True
        break

    last_local_errors = check["errors"]
    if attempt > max_local_retries:
        break

    fix = await agent(
        prompt=(
            f"Local closed-loop auto-fix attempt {attempt}/{max_local_retries} for {stage_name}.\n"
            f"Exact local verification errors:\n{last_local_errors}\n\n"
            f"Diagnose the root cause, fix the code or tests cleanly (follow Swift 6 & AGENTS.md rules), "
            f"and confirm the fix compiles. Do NOT commit or push yet."
        ),
        schema={"type": "string"},
        role=f"Local Fixer #{attempt}",
        workspace="inherit",
    )
    log(f"[local fix #{attempt}] {fix}")

if not local_passed:
    log(f"CIRCUIT BREAKER TRIPPED (Local): still failing after {max_local_retries} auto-fix retries.")
    log(last_local_errors)
    raise RuntimeError(f"Local verification failed after {max_local_retries} retries. Escalating to user.")

# --- Phase 4: Atomic Conventional Commits & Push stage/* ---
phase(f"4. Atomic Commits & Push ({branch})")
commit_res = await agent(
    prompt=(
        f"Read `.agents/skills/sheaf-commit-gate/SKILL.md`.\n"
        f"Stage and commit all current changes on `{branch}` as clean, atomic Conventional Commits "
        f"(split logically by module/feature/tests — never stack unrelated work into 1 commit).\n"
        + (
            f"Then check if `$HOME/.local/bin/gh auth status` succeeds; if authenticated, push non-force via "
            f"`git push -u origin {branch}` so GitHub Actions CI runs. NEVER push to `main`."
            if run_ci
            else "Do NOT push (run_ci=False)."
        )
    ),
    schema={"type": "string"},
    role="Commit & Push",
    model="flash",
    workspace="inherit",
)
log("Commit & push:", commit_res)

# --- Phase 5: Cloud CI Watch & Self-Healing Loop (max 4 retries) ---
if run_ci:
    phase(f"5. Cloud CI Watch & Self-Heal (max {max_ci_retries} retries)")
    ci_passed = False
    last_ci_logs = ""

    for ci_attempt in range(1, max_ci_retries + 2):
        ci_check = await agent(
            prompt=(
                f"Check GitHub Actions CI runs for the latest commit on `{branch}` using `$HOME/.local/bin/gh`:\n"
                f"1. Run `$HOME/.local/bin/gh auth status`. If not authenticated, immediately return "
                f"status='skipped_unauthenticated'.\n"
                f"2. Wait a few seconds for workflows (`ci-core-linux.yml`, `ci-ios-macos.yml`) to appear for HEAD SHA, "
                f"then watch them to completion with `$HOME/.local/bin/gh run watch <id> --exit-status`.\n"
                f"3. If ALL runs succeed, return status='passed'.\n"
                f"4. If ANY run fails, collect the failing run IDs and run `$HOME/.local/bin/gh run view <id> --log-failed` "
                f"(keep the relevant compiler/test failure lines) and return status='failed' with failure_logs."
            ),
            schema=CI_SCHEMA,
            role=f"CI Watch #{ci_attempt}",
            model="flash",
            workspace="inherit",
        )
        log(f"[ci #{ci_attempt}] status={ci_check['status']} — {ci_check['summary']}")

        if ci_check["status"] in ("passed", "skipped_unauthenticated"):
            ci_passed = True
            break

        last_ci_logs = ci_check["failure_logs"]
        if ci_attempt > max_ci_retries:
            break

        ci_fix = await agent(
            prompt=(
                f"Cloud CI closed-loop auto-fix attempt {ci_attempt}/{max_ci_retries} on `{branch}`.\n"
                f"Failed GitHub Actions logs:\n{last_ci_logs}\n\n"
                f"Steps:\n"
                f"1. Diagnose the exact Xcode / iOS Simulator / XCUITest / Swift failure.\n"
                f"2. Apply the minimal, clean fix.\n"
                f"3. Run `source $HOME/.local/share/swiftly/env.sh && swift test` locally to verify.\n"
                f"4. Create an atomic commit `fix(ci): <concise summary>` and run `git push origin {branch}` (non-force)."
            ),
            schema={"type": "string"},
            role=f"CI Fixer #{ci_attempt}",
            workspace="inherit",
        )
        log(f"[ci fix #{ci_attempt}] {ci_fix}")

    if not ci_passed:
        log(f"CIRCUIT BREAKER TRIPPED (Cloud CI): still failing after {max_ci_retries} auto-fix retries.")
        log(last_ci_logs)
        raise RuntimeError(f"GitHub Actions CI failed after {max_ci_retries} retries. Escalating to user.")

    # --- Phase 6: Open/Update PR to main ---
    phase("6. PR Handoff to User (Manual Merge)")
    pr_res = await agent(
        prompt=(
            f"If `$HOME/.local/bin/gh auth status` succeeds and `{branch}` has commits ahead of `main`, "
            f"check `gh pr list --head {branch}` and create a Pull Request into `main` if none exists "
            f"(title: `{stage_name}`, body summarizing atomic commits and passed Linux + macOS XCUITest checks). "
            f"NEVER merge the PR — return the PR URL (or note why PR creation was skipped)."
        ),
        schema={"type": "string"},
        role="Open PR",
        model="flash",
        workspace="inherit",
    )
    log("PR handoff:", pr_res)

log(f"Closed-loop factory completed cleanly for {stage_name} on `{branch}`.")
