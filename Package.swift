// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Pomodoro",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "Pomodoro", targets: ["PomodoroApp"])
    ],
    targets: [
        .target(name: "PomodoroCore", path: "Sources/PomodoroCore"),
        .executableTarget(
            name: "PomodoroApp",
            dependencies: ["PomodoroCore"],
            path: "Sources/PomodoroApp"
        ),
        .testTarget(
            name: "PomodoroCoreTests",
            dependencies: ["PomodoroCore"],
            path: "Tests/PomodoroCoreTests"
        )
    ]
)
