"""Parameterized Orchestrator Workflow: Parallel Figma Screen Section Slicing.

Invoke via:
  run_workflow(
      ScriptPath=".agents/workflows/slice_screens.py",
      Args={"shards": [{"name": "feat-library", "dir": "Sources/SheafUI/Features/Library/", "nodes": "Section B (2:1882)", "dark_nodes": "02.1..02.13 in 2:30200"}]},
      Description="Slice Figma screen sections in parallel",
  )
"""

FIGMA_FILE_KEY = "WttmXZmLtatf7FcpkqUyip"
shards = args.get("shards", [])

if not shards:
    raise ValueError("Pass `Args={'shards': [...]}` with name, dir, nodes, and optional dark_nodes.")

RESULT_SCHEMA = {
    "type": "object",
    "properties": {
        "shard": {"type": "string"},
        "files_modified": {"type": "array", "items": {"type": "string"}},
        "dark_mode_verified": {"type": "boolean"},
        "notes": {"type": "string"},
    },
    "required": ["shard", "files_modified", "dark_mode_verified", "notes"],
}

phase("Slice Figma Screen Shards in Parallel")
results = await parallel(
    shards,
    lambda s: agent(
        prompt=(
            f"Implement Sheaf screen shard `{s['name']}`.\n"
            f"1. Read `.agents/skills/sheaf-figma-slice/SKILL.md`, `figma-design-to-code`, `figma-swiftui`, "
            f"and `.agents/rules/swift6-ios26.md`.\n"
            f"2. Start a Figma session for `{FIGMA_FILE_KEY}` and inspect Light frames: {s['nodes']}"
            + (f" and Dark frames: {s['dark_nodes']}" if s.get("dark_nodes") else "")
            + " using `get_design_context(clientLanguages: 'swift', clientFrameworks: 'swiftui')` + `get_screenshot`.\n"
            f"3. Compose screens from `Sources/SheafUI/DesignSystem/` components and bind state to `@MainActor @Observable` "
            f"view models backed by `SheafCore`.\n"
            f"4. Write files ONLY inside `{s['dir']}`. Do NOT run git commit or touch sibling feature folders."
        ),
        schema=RESULT_SCHEMA,
        role=f"Screen {s['name']}",
        workspace="inherit",
    ),
)

for r in results:
    log(
        f"[{r['shard']}] dark_ok={r['dark_mode_verified']} files={len(r['files_modified'])}: "
        f"{', '.join(r['files_modified'])}"
    )
    if r["notes"]:
        log(f"  notes: {r['notes']}")
