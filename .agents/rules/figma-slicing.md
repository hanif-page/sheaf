---
description: Mandatory Figma-to-SwiftUI slicing rules for Sheaf file WttmXZmLtatf7FcpkqUyip.
---

# Figma Slicing Rules (Sheaf)

1. **Always load required skills first:** Before calling `get_design_context`, read `figma-design-to-code`, `figma-swiftui`, and `.agents/skills/sheaf-figma-slice/SKILL.md`.
2. **Always start a Figma file session:** Call `create_session(fileKey: "WttmXZmLtatf7FcpkqUyip", ...)` and pass `sessionId` on every subsequent Figma tool call.
3. **Request SwiftUI framing:** Call `get_design_context` with `clientLanguages: "swift"` and `clientFrameworks: "swiftui"`. Also inspect `get_screenshot` for visual truth.
4. **Never transliterate web CSS:** Treat React/Tailwind reference output from Figma as structural intent only. Build idiomatic iOS 26 SwiftUI views (`NavigationStack`, `List`, `LazyVGrid`, `.sheet`, `.confirmationDialog`, `.contextMenu`, `.swipeActions`).
5. **Tokens over raw hex:** Map every color to `SheafColor` tokens (from `Assets.xcassets` / `SheafColors.swift`) or semantic iOS colors (`Color(.systemBackground)`, `Color.secondary`). Never scatter raw hex values inside feature views.
6. **SF Symbols verbatim:** Use the exact SF Symbol names from Figma (`02 Components` `2:414`–`2:525` and `docs/sheaf_figma_design_prompt.md` Section 1.5).
7. **Light & Dark parity:** Whenever slicing a screen that has a Dark variant on `04 Screens: Dark` (`2:30200`), inspect the Dark frame too and verify document thumbnails remain white (`page/paper`) over `bg/canvas` (`#121212`).
8. **Component reuse:** Always compose screens from `Sources/SheafUI/DesignSystem/Components/` rather than duplicating row, button, toolbar, or sheet styling.
