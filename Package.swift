// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Sheaf",
    platforms: [
        .iOS("26.0")
    ],
    products: [
        .library(
            name: "SheafCore",
            targets: ["SheafCore"]
        ),
        .library(
            name: "SheafUI",
            targets: ["SheafUI"]
        ),
        .library(
            name: "SheafApp",
            targets: ["SheafApp"]
        )
    ],
    dependencies: [
        // Stage 7: GoogleSignIn-iOS will be added here when integrating Google Drive sync.
    ],
    targets: [
        .target(
            name: "SheafCore",
            path: "Sources/SheafCore",
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        ),
        .target(
            name: "SheafUI",
            dependencies: ["SheafCore"],
            path: "Sources/SheafUI",
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        ),
        .target(
            name: "SheafApp",
            dependencies: ["SheafCore", "SheafUI"],
            path: "Sources/SheafApp",
            exclude: ["Info.plist"],
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        ),
        .testTarget(
            name: "SheafCoreTests",
            dependencies: ["SheafCore"],
            path: "Tests/SheafCoreTests",
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        )
    ]
)
