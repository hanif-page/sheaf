"""Post-Stage Parallel Verification Workflow (No CI/CD — Local Quality Audit).

Invoke via:
  run_workflow(
      ScriptPath=".agents/workflows/verify_stage.py",
      Args={"stage": "Stage 2"},
      Description="Run parallel post-stage verification audit",
  )
"""

stage_name = args.get("stage", "Current Stage")

CHECKS = [
    {
        "name": "core-tests",
        "prompt": (
            "Verify SheafCore unit tests and Linux build isolation:\n"
            "1. Check that `Sources/SheafCore/` has zero imports of UIKit, SwiftUI, VisionKit, PDFKit, PhotosUI, or CoreImage.\n"
            "2. If `swift` is installed on PATH, run `swift test` and report exact pass/fail counts; otherwise report 'swift not installed yet'.\n"
            "Return concise findings."
        ),
    },
    {
        "name": "ui-token-audit",
        "prompt": (
            "Audit `Sources/SheafUI/` (if present) for design-system & Swift 6 discipline:\n"
            "1. Flag any hardcoded hex color literals outside `SheafColors.swift` / `Assets.xcassets`.\n"
            "2. Flag any force unwraps (`!`) or `nonisolated(unsafe)`.\n"
            "3. Verify iOS-only files are guarded appropriately and reuse DesignSystem components.\n"
            "Return concise findings."
        ),
    },
    {
        "name": "git-secrets-audit",
        "prompt": (
            "Audit git cleanliness and secret hygiene:\n"
            "1. Run `git status --short` and check no `.build/`, `.xtool/`, `*.ipa`, or `Config/Secrets.plist` is tracked or staged.\n"
            "2. Verify no real Google OAuth Client IDs exist in tracked files.\n"
            "3. Verify recent commit messages follow Conventional Commits (`<type>(<scope>): <summary>`).\n"
            "Return concise findings."
        ),
    },
]

CHECK_SCHEMA = {
    "type": "object",
    "properties": {
        "check": {"type": "string"},
        "passed": {"type": "boolean"},
        "summary": {"type": "string"},
    },
    "required": ["check", "passed", "summary"],
}

phase(f"Verify {stage_name}")
results = await parallel(
    CHECKS,
    lambda c: agent(
        prompt=c["prompt"],
        schema=CHECK_SCHEMA,
        role=f"Audit {c['name']}",
        model="flash",
        workspace="inherit",
    ),
)

all_passed = True
for r in results:
    status = "PASS" if r["passed"] else "FAIL"
    if not r["passed"]:
        all_passed = False
    log(f"[{status}] {r['check']}: {r['summary']}")

log(f"Overall {stage_name} verification: {'PASSED' if all_passed else 'NEEDS ATTENTION'}")
