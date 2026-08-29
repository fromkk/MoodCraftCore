// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MoodCraftCore",
    platforms: [
        .iOS(.v26),
    ],
    products: [
        .library(name: "MusicTheory", targets: ["MusicTheory"]),
        .library(name: "MoodPresets", targets: ["MoodPresets"]),
        .library(name: "Composition", targets: ["Composition"]),
        .library(name: "AudioEngine", targets: ["AudioEngine"]),
        .library(name: "AIComposition", targets: ["AIComposition"]),
    ],
    dependencies: [
        .package(url: "https://github.com/AudioKit/AudioKit.git", from: "5.6.5"),
        .package(url: "https://github.com/AudioKit/AudioKitEX.git", from: "5.6.0"),
        .package(url: "https://github.com/AudioKit/SoundpipeAudioKit.git", from: "5.6.0"),
    ],
    targets: [
        .target(name: "MusicTheory"),
        .target(
            name: "MoodPresets",
            dependencies: ["MusicTheory"]
        ),
        .target(
            name: "Composition",
            dependencies: ["MusicTheory", "MoodPresets"]
        ),
        .target(
            name: "AudioEngine",
            dependencies: [
                "Composition",
                .product(name: "AudioKit", package: "AudioKit"),
                .product(name: "AudioKitEX", package: "AudioKitEX"),
                .product(name: "SoundpipeAudioKit", package: "SoundpipeAudioKit"),
            ]
        ),
        .target(
            name: "AIComposition",
            dependencies: ["MusicTheory", "MoodPresets", "Composition", "AudioEngine"]
        ),
        .testTarget(name: "MusicTheoryTests", dependencies: ["MusicTheory"]),
        .testTarget(name: "MoodPresetsTests", dependencies: ["MoodPresets"]),
        .testTarget(name: "CompositionTests", dependencies: ["Composition"]),
    ],
    swiftLanguageModes: [.v6]
)
