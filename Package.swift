// swift-tools-version: 6.4

import PackageDescription

let GUILinkerSettings: [LinkerSetting] = [
    .unsafeFlags(["-Xlinker", "/SUBSYSTEM:WINDOWS"], .when(configuration: .release)),
    // Update the entry point to point to the generated swift function, this lets us keep the same main method
    // for debug/release
    .unsafeFlags(["-Xlinker", "/ENTRY:mainCRTStartup"], .when(configuration: .release)),
    .unsafeFlags(["-Xlinker", "Sources/App/Assets/RC/App.res"]),
]

// 模块目标默认 MainActor 隔离。App 入口不设：defaultIsolation 会为继承的 nonisolated
// required 构造器合成 MainActor 覆写，与框架 App 的构造链冲突。
let GUISwiftSettings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self)
]

let package = Package(
    name: "Swift-WinUI-Gallery",
    dependencies: [
        .package(url: "https://github.com/rayman-zhao/RsUI", branch: "main"),
        // 入口文件直接 import WinUI
        .package(url: "https://github.com/rayman-zhao/swift-winui", branch: "main"),
    ],
    targets: [
        .target(
            name: "ControlsModule",
            dependencies: [
                .product(name: "RsUI", package: "RsUI"),
                .product(name: "WinUI", package: "swift-winui"),
            ],
            path: "Sources/Modules/Controls",
            swiftSettings: GUISwiftSettings
        ),
        .target(
            name: "HomeModule",
            dependencies: [
                .product(name: "RsUI", package: "RsUI"),
                .product(name: "WinUI", package: "swift-winui"),
            ],
            path: "Sources/Modules/Home",
            swiftSettings: GUISwiftSettings
        ),
        .executableTarget(
            name: "SwiftWinUIGallery",
            dependencies: [
                .product(name: "RsUI", package: "RsUI"),
                .product(name: "WinUI", package: "swift-winui"),
                .target(name: "ControlsModule"),
                .target(name: "HomeModule"),
            ],
            path: "Sources/App",
            resources: [
                .process("Assets")
            ],
            linkerSettings: GUILinkerSettings
        )
    ]
)
