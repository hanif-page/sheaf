# Sheaf

A minimal, lightweight, open-source (MIT) native iOS 26 PDF document scanner built with Swift 6, SwiftUI, VisionKit, Vision, CoreImage, and PDFKit.

- **Target:** iPhone 11 (`414 × 896 pt`, `@2x`) · iOS 26+ (Liquid Glass UI)
- **Storage:** Saves PDFs directly into **Files → On My iPhone → Sheaf** (with optional one-way Google Drive mirror sync)
- **Workflow:** Closed-loop Antigravity software factory (local Ubuntu 24.04 Swift 6 tests & lifecycle hooks + GitHub Actions `macos-26` Xcode Simulator & XCUITest + `xtool dev` / SideStore on physical iPhone 11)

## Repository Structure

```text
sheaf/
├── .github/workflows/      # GitHub Actions CI (Ubuntu Core + macOS 26 Xcode/XCUITest/IPA)
├── .agents/
│   ├── hooks.json          # Antigravity PreToolUse safety guard & Stop closed-loop gate
│   ├── hooks/              # Python hook scripts (4-retry circuit breaker)
│   ├── rules/              # Swift 6, Figma slicing, testing gates, git policy
│   ├── skills/             # Custom project skills
│   └── workflows/          # run_workflow closed-loop & parallel slicing orchestrators
├── docs/                   # Requirements, Figma design prompt, and setup guides
├── Config/                 # Secrets.example.plist (real Secrets.plist is gitignored)
├── Sources/
│   ├── SheafCore/          # Cross-platform pure Swift 6 domain engine (tested on Linux & iOS)
│   ├── SheafUI/            # iOS 26 SwiftUI design system, views, and Apple framework bridges
│   └── SheafApp/           # iOS app entry point, Info.plist, and Assets
├── Tests/
│   ├── SheafCoreTests/     # Swift Testing unit & integration tests
│   └── SheafUITests/       # XCUITest automated UI test suite (macOS Simulator CI)
├── Package.swift           # Swift Package Manager manifest
├── project.yml             # XcodeGen spec for macOS CI & XCUITest (generates gitignored .xcodeproj)
└── xtool.yml               # xtool iOS bundle configuration (Ubuntu -> iPhone 11)
```

## Documentation

- [Requirements & Architecture Specification](docs/sheaf_requirements.md)
- [Figma Design Specification](docs/sheaf_figma_design_prompt.md)
- [Ubuntu 24.04 Local Toolchain Setup Guide](docs/setup/ubuntu_toolchain_guide.md)

## Quick Commands

```bash
# Run pure Swift core unit tests on Ubuntu 24.04
swift test

# Build, sign, and deploy to connected iPhone 11
xtool dev
```

## License

MIT — see [LICENSE](LICENSE).
