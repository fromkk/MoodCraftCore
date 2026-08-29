import MoodPresets
import MusicTheory

extension AICompositionParameters {
    func toMoodPreset() -> MoodPreset {
        let base = basePreset.moodPreset
        let activity = max(0, min(1, activityLevel))
        let space = max(0, min(1, spaciousness))

        let arpDensity = 0.15 + activity * 0.50
        let melDensity = 0.10 + activity * 0.55
        let reverbMix = 0.20 + space * 0.55

        let droneAttack = 4.0 - activity * 3.5
        let droneRelease = 5.0 - activity * 4.0
        let droneWaveform: ToneSpec.Waveform = activity < 0.4 ? .sine : (activity < 0.7 ? .triangle : .sawtooth)

        let arpAttack = max(0.005, 0.3 - activity * 0.295)
        let arpRelease = max(0.4, 2.5 - activity * 2.1)
        let arpWaveform: ToneSpec.Waveform = activity < 0.5 ? .sine : .triangle

        let melAttack = max(0.005, 0.2 - activity * 0.195)
        let melRelease = max(0.3, 2.0 - activity * 1.7)
        let melWaveform: ToneSpec.Waveform = activity < 0.3 ? .triangle : (activity < 0.7 ? .sine : .square)

        let bpmDouble = Double(bpm)

        return MoodPreset(
            id: .ai,
            scaleKind: scaleKind.scaleKind,
            scaleRoot: scaleRoot.pitchClass,
            progressions: base.progressions,
            suggestedBPMRange: max(40, bpmDouble - 10)...min(160, bpmDouble + 10),
            initialBPM: bpmDouble,
            droneEnabled: droneEnabled,
            arpeggioDensity: arpDensity,
            melodyDensity: melDensity,
            percussion: base.percussion,
            droneTone: ToneSpec(
                waveform: droneWaveform,
                attack: droneAttack,
                decay: 0.4 + space * 0.6,
                sustain: 0.7,
                release: droneRelease,
                detuneCents: 4.0 + activity * 4.0,
                baseVolume: 0.18
            ),
            arpeggioTone: ToneSpec(
                waveform: arpWaveform,
                attack: arpAttack,
                decay: max(0.15, 0.4 - activity * 0.2),
                sustain: 0.3,
                release: arpRelease,
                baseVolume: 0.18
            ),
            melodyTone: ToneSpec(
                waveform: melWaveform,
                attack: melAttack,
                decay: 0.25,
                sustain: 0.4,
                release: melRelease,
                baseVolume: 0.22
            ),
            reverbMix: reverbMix
        )
    }
}

extension AIScaleKind {
    var scaleKind: Scale.Kind {
        switch self {
        case .minorPentatonic: .minorPentatonic
        case .majorPentatonic: .majorPentatonic
        case .dorian: .dorian
        case .mixolydian: .mixolydian
        case .lydian: .lydian
        }
    }

    var displayName: String {
        switch self {
        case .minorPentatonic: "Minor Pentatonic"
        case .majorPentatonic: "Major Pentatonic"
        case .dorian: "Dorian"
        case .mixolydian: "Mixolydian"
        case .lydian: "Lydian"
        }
    }
}

extension AIScaleRoot {
    var pitchClass: PitchClass {
        switch self {
        case .c: .c
        case .cSharp: .cSharp
        case .d: .d
        case .dSharp: .dSharp
        case .e: .e
        case .f: .f
        case .fSharp: .fSharp
        case .g: .g
        case .gSharp: .gSharp
        case .a: .a
        case .aSharp: .aSharp
        case .b: .b
        }
    }

    var displayName: String {
        switch self {
        case .c: "C"
        case .cSharp: "C#"
        case .d: "D"
        case .dSharp: "D#"
        case .e: "E"
        case .f: "F"
        case .fSharp: "F#"
        case .g: "G"
        case .gSharp: "G#"
        case .a: "A"
        case .aSharp: "A#"
        case .b: "B"
        }
    }
}

extension AIBasePreset {
    var moodPreset: MoodPreset {
        switch self {
        case .drift: .drift
        case .calm: .calm
        case .focus: .focus
        case .groove: .groove
        case .energetic: .energetic
        }
    }

    var displayName: String {
        switch self {
        case .drift: "Drift"
        case .calm: "Calm"
        case .focus: "Focus"
        case .groove: "Groove"
        case .energetic: "Energetic"
        }
    }
}
