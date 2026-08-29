# MoodCraftCore

A Swift Package that provides the audio composition engine powering [MoodCraft](https://github.com/fromkk/MoodCraft) — an ambient music app for iOS.

## Modules

| Module | Description |
|--------|-------------|
| `MusicTheory` | Scale, pitch class, chord, and progression primitives. No external dependencies. |
| `MoodPresets` | `MoodPreset` and `ToneSpec` data structures, plus 5 built-in mood presets. |
| `Composition` | Step-based composition engine and bar scheduler. |
| `AudioEngine` | 4-layer AudioKit synthesizer — drone, arpeggio, melody, and percussion voices. |
| `AIComposition` | Foundation Models integration that generates composition parameters from a text prompt and evolves them over time. Requires iOS 26+. |

## Requirements

- iOS 26+
- Swift 6
- Xcode 26+

## Installation

Add the package in Xcode via **File → Add Package Dependencies**, or add it manually to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/fromkk/MoodCraftCore.git", from: "0.1.0"),
],
```

Then add the targets you need:

```swift
.target(
    name: "MyApp",
    dependencies: [
        .product(name: "AudioEngine", package: "MoodCraftCore"),
        .product(name: "Composition", package: "MoodCraftCore"),
        .product(name: "AIComposition", package: "MoodCraftCore"),
    ]
),
```

## Usage

### Play a preset

```swift
import AudioEngine
import Composition
import MoodPresets

let engine = CompositionEngine()
try engine.start()
engine.setPreset(.calm)
```

### Generate music from a text prompt (iOS 26+)

```swift
import AIComposition

let session = AICompositionSession(engine: engine)
try await session.start(prompt: "Rainy evening, introspective and slow")
// Music plays and evolves automatically every 16 bars.

session.stop()
```

### Build a custom preset

```swift
import MoodPresets
import MusicTheory

let preset = MoodPreset(
    id: .calm,
    scaleKind: .dorian,
    scaleRoot: .d,
    progressions: [[.i, .iv, .VII, .i]],
    suggestedBPMRange: 60...80,
    initialBPM: 70,
    droneEnabled: true,
    arpeggioDensity: 0.3,
    melodyDensity: 0.2,
    percussion: .init(kickPattern: [], snarePattern: [], hihatPattern: []),
    droneTone: ToneSpec(waveform: .sine, attack: 2.0, decay: 0.5, sustain: 0.8, release: 3.0, baseVolume: 0.2),
    arpeggioTone: ToneSpec(waveform: .triangle, attack: 0.05, decay: 0.3, sustain: 0.4, release: 1.0, baseVolume: 0.18),
    melodyTone: ToneSpec(waveform: .sine, attack: 0.1, decay: 0.25, sustain: 0.5, release: 1.5, baseVolume: 0.22),
    reverbMix: 0.45
)
engine.setPreset(preset)
```

## Architecture

```
MusicTheory
    └── MoodPresets
            └── Composition
                    └── AudioEngine
                            └── AIComposition (FoundationModels)
```

Each module only depends on the ones above it. You can adopt just `MusicTheory` and `MoodPresets` without pulling in AudioKit if you bring your own audio backend.

## Dependencies

- [AudioKit](https://github.com/AudioKit/AudioKit) 5.6+
- [AudioKitEX](https://github.com/AudioKit/AudioKitEX) 5.6+
- [SoundpipeAudioKit](https://github.com/AudioKit/SoundpipeAudioKit) 5.6+
- Apple [Foundation Models](https://developer.apple.com/documentation/foundationmodels) (system framework, iOS 26+) — required only by `AIComposition`

## License

MIT — see [LICENSE](LICENSE).
