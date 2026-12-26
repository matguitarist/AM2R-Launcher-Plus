// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "AM2RLauncherPlus",
    platforms: [.macOS(.v26)],
    dependencies: [
        // Profile names and files, save backups, upstream updates, shared by my game launchers.
        .package(url: "https://github.com/matguitarist/LauncherKit", from: "0.10.0"),
        // Launcher updates (S-032). build.sh embeds Sparkle.framework in Contents/Frameworks.
        // Sparkle updates, the language picker and window behavior, shared by my Mac apps. Brings Sparkle.
        .package(url: "https://github.com/matguitarist/AppShellKit", from: "0.5.0"),
        // The Log page's viewer, shared by my Mac apps.
        .package(url: "https://github.com/matguitarist/LogKit", from: "0.8.0"),
        // Every command the launcher runs (the engine, codesign, osascript), shared by my Mac apps.
        .package(url: "https://github.com/matguitarist/ProcessKit", from: "0.5.0"),
        // Zips and .7z in, save backups out, with Zip Slip checks; shared by my Mac apps.
        .package(url: "https://github.com/matguitarist/ArchiveKit", from: "0.4.1"),
        // Moving the data folder to another disk without losing a file; shared by my Mac apps.
        .package(url: "https://github.com/matguitarist/FileKit", from: "0.5.0"),
        // The self-test's lines and the snapshots' captures, shared by my Mac apps.
        .package(url: "https://github.com/matguitarist/AppTestKit", from: "0.4.0"),
        // Controllers, their buttons' names and icons, shared by my apps.
        .package(url: "https://github.com/matguitarist/ControllerKit", from: "0.9.0"),
    ],
    targets: [
        // Rules and data logic with no SwiftUI, so tests run without the app.
        .target(name: "AM2RLauncherPlusKit", dependencies: [.product(name: "LauncherKit", package: "LauncherKit"), .product(name: "LogKit", package: "LogKit"),
                                                     .product(name: "ProcessKit", package: "ProcessKit"), .product(name: "FileKit", package: "FileKit"), .product(name: "ArchiveKit", package: "ArchiveKit"),
                                                     .product(name: "ControllerKit", package: "ControllerKit")]),
        .executableTarget(
            name: "AM2RLauncherPlus",
            dependencies: ["AM2RLauncherPlusKit", .product(name: "AppShellDesign", package: "AppShellKit"), .product(name: "AppShellUpdates", package: "AppShellKit"), .product(name: "ArchiveKit", package: "ArchiveKit"),
                           .product(name: "LauncherKitUI", package: "LauncherKit"),
                           .product(name: "LogKitUI", package: "LogKit"), .product(name: "ProcessKit", package: "ProcessKit"), .product(name: "FileKit", package: "FileKit"),
                           .product(name: "AppTestKit", package: "AppTestKit"), .product(name: "ControllerKitUI", package: "ControllerKit")],
            // The Play page's header: an in-game screenshot of AM2R (README, Credits).
            resources: [.copy("Resources/Header.heic")],
            // App code runs on the main thread unless you say otherwise.
            swiftSettings: [.defaultIsolation(MainActor.self)],
            linkerSettings: [.unsafeFlags(["-Xlinker", "-rpath", "-Xlinker", "@executable_path/../Frameworks"])]
        ),
        .testTarget(name: "AM2RLauncherPlusKitTests", dependencies: ["AM2RLauncherPlusKit", .product(name: "LogKit", package: "LogKit"),
                                                                 .product(name: "ProcessKit", package: "ProcessKit"), .product(name: "FileKit", package: "FileKit"), .product(name: "ArchiveKit", package: "ArchiveKit"),
                                                                 .product(name: "ControllerKit", package: "ControllerKit")]),
    ]
)
