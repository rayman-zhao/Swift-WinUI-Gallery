// swift-tools-version: 6.4

import PackageDescription

let GUILinkerSettings: [LinkerSetting] = [
    .unsafeFlags(["-Xlinker", "/SUBSYSTEM:WINDOWS"], .when(configuration: .release)),
    // Update the entry point to point to the generated swift function, this lets us keep the same main method
    // for debug/release
    .unsafeFlags(["-Xlinker", "/ENTRY:mainCRTStartup"], .when(configuration: .release)),
    .unsafeFlags(["-Xlinker", "Sources/App/Assets/RC/App.res"]),
    // Debug 嵌入 supportedOS 声明（输入法需要，见清单文件）；Release 由随包外置的 exe.manifest 负责
    .unsafeFlags(
        ["-Xlinker", "/MANIFEST:EMBED", "-Xlinker", "/MANIFESTINPUT:Sources/App/Assets/RC/App.debug.manifest"],
        .when(configuration: .debug)),
]

// 模块目标默认 MainActor 隔离。App 入口不设：defaultIsolation 会为继承的 nonisolated
// required 构造器合成 MainActor 覆写，与框架 App 的构造链冲突。
let GUISwiftSettings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self)
]

// 内容模块，顺序同上游导航，本库自己的 SwiftOnWinUI 排在上游的三个特殊分区之后。目录 Sources/Modules/<名字>，模块名 <名字>Module。
let contentModules = [
    "Fundamentals", "Design", "Accessibility", "SwiftOnWinUI",
    "BasicInput", "Collections", "DateAndTime", "DialogsAndFlyouts", "Layout", "Media",
    "MenusAndToolbars", "Motion", "Navigation", "Scrolling", "Shell", "StatusAndInfo",
    "Styles", "System", "Text", "Windowing",
]

// 个别模块额外依赖的包。
let contentModulePackages: [String: [Target.Dependency]] = [
    // ContentIsland 示例用 Win2D 载入头盔模型的贴图。
    "System": [.product(name: "Win2D", package: "swift-win2d")],
]

let contentTargets: [Target] = contentModules.map { name in
    .target(
        name: "\(name)Module",
        dependencies: [
            .product(name: "RsUI", package: "RsUI"),
            .product(name: "WinUI", package: "swift-winui"),
            .target(name: "ControlsModule"),
        ] + (contentModulePackages[name] ?? []),
        path: "Sources/Modules/\(name)",
        swiftSettings: GUISwiftSettings
    )
}

let contentDependencies: [Target.Dependency] = contentModules.map { .target(name: "\($0)Module") }

let package = Package(
    name: "Swift-WinUI-Gallery",
    dependencies: [
        .package(url: "https://github.com/rayman-zhao/RsUI", branch: "main"),
        // 入口文件直接 import WinUI
        .package(url: "https://github.com/rayman-zhao/swift-winui", branch: "main"),
        .package(url: "https://github.com/rayman-zhao/swift-win2d", branch: "main"),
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
                .target(name: "ControlsModule"),
            ],
            path: "Sources/Modules/Home",
            swiftSettings: GUISwiftSettings
        ),
    ] + contentTargets + [
        .executableTarget(
            name: "SwiftWinUIGallery",
            dependencies: [
                .product(name: "RsUI", package: "RsUI"),
                .product(name: "WinUI", package: "swift-winui"),
                .target(name: "ControlsModule"),
                .target(name: "HomeModule"),
            ] + contentDependencies,
            path: "Sources/App",
            resources: [
                .process("Assets")
            ],
            linkerSettings: GUILinkerSettings
        )
    ]
)
