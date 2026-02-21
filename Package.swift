// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "JARVIS-Menu",
    platforms: [
        .macOS(.v13)
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "JARVIS-Menu",
            path: ".",
            exclude: ["README.md", "Info.json"]
        )
    ]
)
