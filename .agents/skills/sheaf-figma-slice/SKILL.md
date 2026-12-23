---
name: sheaf-figma-slice
description: >-
  Slices SwiftUI design tokens, components, and screens for Sheaf directly from
  Figma file WttmXZmLtatf7FcpkqUyip. Use whenever implementing or auditing any
  SwiftUI view, design token, or component in Sources/SheafUI/.
---

# Sheaf Figma → SwiftUI Slicing SOP

## Target Figma File
- **File Key:** `WttmXZmLtatf7FcpkqUyip`
- **Pages:**
  - `0:1` — `00 Cover`
  - `2:2` (`2:170`) — `01 Foundations`
  - `2:3` — `02 Components` (SF Symbols `2:414`–`2:525`, Components `2:567`–`2:1599`)
  - `2:4` — `03 Screens: Light` (Sections `A` `2:1881`, `B` `2:1882`, `C` `2:9957`, `D` `2:9958`, `F` `2:9959`, `G` `2:15500`, `H` `2:15501`, `I` `2:15502`, `J` `2:15503`, `K` `2:15504`, `M` `2:26242`, `N` `2:26243`)
  - `2:5` (`2:30200`) — `04 Screens: Dark` (20 dark-mode screens)
  - `2:6` — `05 System UI References`
  - `2:7` — `06 Prototype`

## Mandatory Slicing Steps
1. **Load built-in Figma skills first:** Read `figma-design-to-code` and `figma-swiftui` (`references/design-to-code.md`).
2. **Create or reuse Figma session:** Call `create_session(fileKey: "WttmXZmLtatf7FcpkqUyip", description: "<task>")` and pass the returned `sessionId` to all subsequent Figma MCP calls.
3. **Inspect target nodes:**
   - Call `get_design_context(fileKey: "WttmXZmLtatf7FcpkqUyip", nodeId: "<id>", clientLanguages: "swift", clientFrameworks: "swiftui", sessionId: "<uuid>")`.
   - Call `get_screenshot` on the same node (and matching Dark mode node in `2:30200` if present) as visual ground truth.
   - For tokens/foundations (`2:170`), also call `get_variable_defs`.
4. **Map to idiomatic iOS 26 SwiftUI:**
   - Use `SheafColors`, `SheafTypography`, `SheafSpacing`, `SheafGlass`, and `SheafSymbols` from `Sources/SheafUI/DesignSystem/`.
   - Compose screens from existing components in `Sources/SheafUI/DesignSystem/Components/`; extend variants rather than duplicating UI.
   - Wire state to `@MainActor @Observable` view models backed by `SheafCore` types — never hardcode mock data into production views (put mock data in `#Preview` only).
   - Enforce `@2x` iPhone 11 geometry (`414 × 896 pt`, `16 pt` side margins, `44×44 pt` minimum touch targets, `0.5 pt` separators).
5. **Verify before finishing:**
   - Confirm zero raw hex color literals outside `SheafColors.swift` / `Assets.xcassets`.
   - Confirm document page thumbnails stay `#FFFFFF` in Dark mode over `bg/canvas` (`#121212`).
   - Run `xtool build` (when toolchain is installed) and check Swift 6 strict concurrency compliance.
