"""Stage 3B Orchestrator Workflow: Parallel Figma Component Slicing (02 Components, 2:3).

Invoke via run_workflow(ScriptPath=".agents/workflows/slice_components.py", Description="Slice Figma 02 Components in parallel").
Assumes Phase 3A (SheafColors, SheafTypography, SheafSpacing, SheafGlass, SheafSymbols) is already committed.
"""

FIGMA_FILE_KEY = "WttmXZmLtatf7FcpkqUyip"

SHARDS = [
    {
        "name": "ui-comp-chrome",
        "dir": "Sources/SheafUI/DesignSystem/Components/Chrome/",
        "nodes": "NavBar (2:600), GlassIconButton (2:613), SearchField (2:638), ScanFAB (2:657), FloatingToolbar (2:1242), PageIndicatorPill (2:1590)",
    },
    {
        "name": "ui-comp-library",
        "dir": "Sources/SheafUI/DesignSystem/Components/Library/",
        "nodes": "DocumentRow (2:904), FolderRow (2:958), SyncBadge (2:983), SectionHeader (2:988), EmptyState (2:1569), SourceOptionRow (2:1479)",
    },
    {
        "name": "ui-comp-pages",
        "dir": "Sources/SheafUI/DesignSystem/Components/Pages/",
        "nodes": "PageThumbnail (2:1186), AddPageTile (2:1197), ColorModeCard (2:1458), CropHandle (2:1576), Loupe (2:1585), UnitStepperField (2:1599)",
    },
    {
        "name": "ui-comp-controls",
        "dir": "Sources/SheafUI/DesignSystem/Components/Controls/",
        "nodes": "PrimaryButton (2:1253), SecondaryButton (2:1262), TextButton (2:1271), SegmentedControl (2:1348), Toggle (2:1355), SettingsCell (2:1400), Chip (2:1405), Sheet (2:1486), Alert (2:1504), ActionSheet (2:1515), ToastBanner (2:1544), ProgressHUD (2:1555)",
    },
]

RESULT_SCHEMA = {
    "type": "object",
    "properties": {
        "shard": {"type": "string"},
        "files_created": {"type": "array", "items": {"type": "string"}},
        "notes": {"type": "string"},
    },
    "required": ["shard", "files_created", "notes"],
}

phase("Slice Figma Components in Parallel")
results = await parallel(
    SHARDS,
    lambda s: agent(
        prompt=(
            f"Slice Sheaf Figma components for shard `{s['name']}`.\n"
            f"1. Read `.agents/skills/sheaf-figma-slice/SKILL.md`, `figma-design-to-code`, and `figma-swiftui`.\n"
            f"2. Call `create_session` for fileKey `{FIGMA_FILE_KEY}` and inspect these nodes via "
            f"`get_design_context(clientLanguages: 'swift', clientFrameworks: 'swiftui')` and `get_screenshot`: {s['nodes']}.\n"
            f"3. Write idiomatic Swift 6 + iOS 26 SwiftUI components ONLY inside `{s['dir']}` using existing "
            f"`Sources/SheafUI/DesignSystem/` tokens (zero hardcoded hex literals).\n"
            f"4. Do NOT commit or touch files outside `{s['dir']}`. Return the list of created files."
        ),
        schema=RESULT_SCHEMA,
        role=f"Slice {s['name']}",
        workspace="inherit",
    ),
)

for r in results:
    log(f"[{r['shard']}] {len(r['files_created'])} file(s): {', '.join(r['files_created'])}")
    if r["notes"]:
        log(f"  notes: {r['notes']}")
