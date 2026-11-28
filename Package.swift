// swift-tools-version: 6.4

import PackageDescription

let GUILinkerSettings: [LinkerSetting] = [
    .unsafeFlags(["-Xlinker", "/SUBSYSTEM:WINDOWS"], .when(configuration: .release)),
    // Update the entry point to point to the generated swift function, this lets us keep the same main method
    // for debug/release
    .unsafeFlags(["-Xlinker", "/ENTRY:mainCRTStartup"], .when(configuration: .release)),
    .unsafeFlags(["-Xlinker", "Sources/App/Assets/RC/AppIcon.res"]),
]

let package = Package(
    name: "Swift-WinUI-Gallery",
    dependencies: [
        .package(url: "https://github.com/rayman-zhao/RsUI", branch: "main"),
        // 入口文件直接 import WinUI
        .package(url: "https://github.com/rayman-zhao/swift-winui", branch: "main"),
    ],
    targets: [
        .executableTarget(
            name: "SwiftWinUIGallery",
            dependencies: [
                .product(name: "RsUI", package: "RsUI"),
                .product(name: "WinUI", package: "swift-winui"),
            ],
            path: "Sources/App",
            resources: [
                .process("Assets")
            ],
            linkerSettings: GUILinkerSettings
        )
    ]
)
