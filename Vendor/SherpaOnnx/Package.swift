// swift-tools-version: 5.9
import PackageDescription

// Local package wrapping the sherpa-onnx + onnxruntime xcframeworks.
// Fetched by scripts/fetch-engine.sh (gitignored binaries).
// The onnxruntime Headers are stripped by that script: both
// xcframeworks otherwise emit include/module.modulemap and Xcode
// fails with "Multiple commands produce".
let package = Package(
    name: "SherpaOnnxKit",
    platforms: [.iOS(.v13)],
    products: [.library(name: "SherpaOnnxKit", targets: ["SherpaOnnxKit"])],
    targets: [
        .binaryTarget(name: "sherpa-onnx", path: "Frameworks/sherpa-onnx.xcframework"),
        .binaryTarget(name: "onnxruntime", path: "Frameworks/onnxruntime.xcframework"),
        .target(
            name: "SherpaOnnxKit",
            dependencies: ["sherpa-onnx", "onnxruntime"],
            path: "Sources/SherpaOnnxKit",
            linkerSettings: [
                .linkedLibrary("c++"),
                .linkedFramework("Accelerate"),
            ]
        ),
    ]
)
