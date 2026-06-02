// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Float16SmokeTest",
    platforms: [
        .macOS(.v11),
        .iOS(.v14),
        .tvOS(.v14),
        .watchOS(.v7),
    ],
    products: [
        .executable(name: "Float16SmokeTest", targets: ["Float16SmokeTest"]),
    ],
    targets: [
        .executableTarget(
            name: "Float16SmokeTest",
            path: "Sources/Float16SmokeTest"
        ),
    ]
)
