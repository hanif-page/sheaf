# Sheaf

A minimal, lightweight, open-source (MIT) native iOS 26 PDF document scanner built with Swift 6, SwiftUI, VisionKit, Vision, CoreImage, and PDFKit.

- **Target:** iPhone 11 (`414 × 896 pt`, `@2x`) · iOS 26+ (Liquid Glass UI)
- **Storage:** Saves PDFs directly into **Files → On My iPhone → Sheaf** (with optional one-way Google Drive mirror sync)
- **Dev Setup:** Built on Ubuntu 24.04 with `xtool` and Swift 6; tested locally with `swift test` (`SheafCore`) and on physical iPhone 11 (`xtool dev`)

## Repository Structure

```text
sheaf/
├── docs/                   # Requirements, Figma design prompt, and setup guides
├── .agents/                # Workspace rules, custom skills, and parallel workflow scripts
├── Config/                 # Secrets.example.plist (real Secrets.plist is gitignored)
├── Sources/
│   ├── SheafCore/          # Cross-platform pure Swift 6 domain engine (tested on Linux)
│   ├── SheafUI/            # iOS 26 SwiftUI design system, views, and Apple framework bridges
│   └── SheafApp/           # iOS app entry point, Info.plist, and Assets
├── Tests/
│   └── SheafCoreTests/     # Swift Testing unit & integration tests
├── Package.swift           # Swift Package Manager manifest
└── xtool.yml               # xtool iOS bundle configuration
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
