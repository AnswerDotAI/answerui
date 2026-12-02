// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "AnswerUI",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "FastTags", targets: ["FastTags"]),
        .library(name: "AnswerUI", targets: ["AnswerUI"]),
    ],
    targets: [
        .target(name: "FastTags", path: "swift/Sources/FastTags"),
        .target(
            name: "AnswerUI",
            dependencies: ["FastTags"],
            path: "swift/Sources/AnswerUI",
            resources: [
                .copy("Resources/styles.css"),
                .copy("Resources/browser.js"),
                .copy("Resources/idiomorph.min.js"),
            ]
        ),
        .testTarget(
            name: "AnswerUITests",
            dependencies: ["FastTags", "AnswerUI"],
            path: "swift/Tests/AnswerUITests"
        ),
    ]
)
