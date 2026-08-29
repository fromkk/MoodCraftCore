import MusicTheory

public extension MoodPreset {
    static let drift: MoodPreset = MoodPreset(
        id: .drift,
        scaleKind: .majorPentatonic,
        scaleRoot: .g,
        progressions: [
            Progression([
                Chord(.g, .maj7),
                Chord(.d, .major),
                Chord(.e, .m7),
                Chord(.c, .maj7),
            ]),
            Progression([
                Chord(.g, .maj7),
                Chord(.e, .m7),
                Chord(.c, .maj7),
                Chord(.d, .major),
            ]),
        ],
        suggestedBPMRange: 50...65,
        initialBPM: 56,
        droneEnabled: true,
        arpeggioDensity: 0.20,
        melodyDensity: 0.15,
        percussion: PercussionConfig(
            kickPattern: Array(repeating: false, count: 16),
            shakerPattern: [
                true, false, false, false,
                false, false, false, false,
                true, false, false, false,
                false, false, false, false,
            ],
            velocity: 0.10
        ),
        droneTone: ToneSpec(
            waveform: .sine,
            attack: 4.0,
            decay: 1.0,
            sustain: 0.8,
            release: 5.0,
            detuneCents: 8,
            baseVolume: 0.18
        ),
        arpeggioTone: ToneSpec(
            waveform: .sine,
            attack: 0.3,
            decay: 0.6,
            sustain: 0.4,
            release: 2.5,
            baseVolume: 0.14
        ),
        melodyTone: ToneSpec(
            waveform: .triangle,
            attack: 0.2,
            decay: 0.5,
            sustain: 0.4,
            release: 2.0,
            baseVolume: 0.18
        ),
        reverbMix: 0.75
    )

    static let calm: MoodPreset = MoodPreset(
        id: .calm,
        scaleKind: .minorPentatonic,
        scaleRoot: .a,
        progressions: [
            Progression([
                Chord(.a, .minor),
                Chord(.g, .major),
                Chord(.f, .major),
                Chord(.g, .major),
            ]),
            Progression([
                Chord(.a, .minor),
                Chord(.c, .major),
                Chord(.g, .major),
                Chord(.f, .major),
            ]),
        ],
        suggestedBPMRange: 60...80,
        initialBPM: 70,
        droneEnabled: true,
        arpeggioDensity: 0.30,
        melodyDensity: 0.20,
        percussion: PercussionConfig(
            kickPattern: Array(repeating: false, count: 16),
            shakerPattern: [
                true, false, true, false,
                true, false, true, false,
                true, false, true, false,
                true, false, true, false,
            ],
            velocity: 0.20
        ),
        droneTone: ToneSpec(
            waveform: .sine,
            attack: 2.5,
            decay: 0.6,
            sustain: 0.75,
            release: 3.0,
            detuneCents: 4,
            baseVolume: 0.22
        ),
        arpeggioTone: ToneSpec(
            waveform: .triangle,
            attack: 0.05,
            decay: 0.4,
            sustain: 0.3,
            release: 1.5,
            baseVolume: 0.18
        ),
        melodyTone: ToneSpec(
            waveform: .triangle,
            attack: 0.03,
            decay: 0.3,
            sustain: 0.4,
            release: 1.2,
            baseVolume: 0.22
        ),
        reverbMix: 0.6
    )

    static let focus: MoodPreset = MoodPreset(
        id: .focus,
        scaleKind: .dorian,
        scaleRoot: .d,
        progressions: [
            Progression([
                Chord(.d, .m7),
                Chord(.g, .major),
                Chord(.d, .m7),
                Chord(.a, .minor),
            ]),
            Progression([
                Chord(.d, .m7),
                Chord(.c, .major),
                Chord(.g, .major),
                Chord(.d, .m7),
            ]),
        ],
        suggestedBPMRange: 80...100,
        initialBPM: 92,
        droneEnabled: true,
        arpeggioDensity: 0.50,
        melodyDensity: 0.45,
        percussion: PercussionConfig(
            kickPattern: [
                true, false, false, false,
                false, false, false, false,
                true, false, false, false,
                false, false, false, false,
            ],
            shakerPattern: [
                false, false, true, false,
                false, false, true, false,
                false, false, true, false,
                false, false, true, false,
            ],
            velocity: 0.50
        ),
        droneTone: ToneSpec(
            waveform: .triangle,
            attack: 1.5,
            decay: 0.4,
            sustain: 0.7,
            release: 2.0,
            detuneCents: 6,
            baseVolume: 0.20
        ),
        arpeggioTone: ToneSpec(
            waveform: .sine,
            attack: 0.02,
            decay: 0.3,
            sustain: 0.3,
            release: 0.8,
            baseVolume: 0.20
        ),
        melodyTone: ToneSpec(
            waveform: .sine,
            attack: 0.01,
            decay: 0.25,
            sustain: 0.4,
            release: 0.7,
            baseVolume: 0.24
        ),
        reverbMix: 0.4
    )

    static let groove: MoodPreset = MoodPreset(
        id: .groove,
        scaleKind: .mixolydian,
        scaleRoot: .g,
        progressions: [
            Progression([
                Chord(.g, .major),
                Chord(.f, .major),
                Chord(.c, .major),
                Chord(.g, .major),
            ]),
            Progression([
                Chord(.g, .major),
                Chord(.c, .major),
                Chord(.f, .major),
                Chord(.g, .major),
            ]),
            Progression([
                Chord(.g, .dom7),
                Chord(.c, .major),
                Chord(.f, .major),
                Chord(.d, .minor),
            ]),
        ],
        suggestedBPMRange: 95...120,
        initialBPM: 108,
        droneEnabled: true,
        arpeggioDensity: 0.55,
        melodyDensity: 0.50,
        percussion: PercussionConfig(
            kickPattern: [
                true, false, false, false,
                false, false, true, false,
                true, false, false, false,
                false, false, false, false,
            ],
            shakerPattern: [
                false, false, true, false,
                true, false, true, false,
                false, false, true, false,
                true, false, true, false,
            ],
            velocity: 0.60
        ),
        droneTone: ToneSpec(
            waveform: .triangle,
            attack: 1.0,
            decay: 0.3,
            sustain: 0.6,
            release: 1.2,
            detuneCents: 5,
            baseVolume: 0.18
        ),
        arpeggioTone: ToneSpec(
            waveform: .triangle,
            attack: 0.01,
            decay: 0.2,
            sustain: 0.25,
            release: 0.5,
            baseVolume: 0.20
        ),
        melodyTone: ToneSpec(
            waveform: .sawtooth,
            attack: 0.005,
            decay: 0.15,
            sustain: 0.3,
            release: 0.4,
            baseVolume: 0.20
        ),
        reverbMix: 0.30
    )

    static let energetic: MoodPreset = MoodPreset(
        id: .energetic,
        scaleKind: .lydian,
        scaleRoot: .c,
        progressions: [
            Progression([
                Chord(.c, .maj7),
                Chord(.g, .major),
                Chord(.a, .minor),
                Chord(.d, .major),
            ]),
            Progression([
                Chord(.c, .maj7),
                Chord(.d, .major),
                Chord(.e, .minor),
                Chord(.g, .major),
            ]),
        ],
        suggestedBPMRange: 110...140,
        initialBPM: 124,
        droneEnabled: true,
        arpeggioDensity: 0.65,
        melodyDensity: 0.65,
        percussion: PercussionConfig(
            kickPattern: [
                true, false, false, false,
                true, false, false, false,
                true, false, false, false,
                true, false, false, false,
            ],
            shakerPattern: [
                false, false, true, false,
                false, false, true, false,
                false, false, true, false,
                false, false, true, false,
            ],
            velocity: 0.70
        ),
        droneTone: ToneSpec(
            waveform: .sawtooth,
            attack: 0.5,
            decay: 0.3,
            sustain: 0.6,
            release: 1.0,
            detuneCents: 8,
            baseVolume: 0.16
        ),
        arpeggioTone: ToneSpec(
            waveform: .sawtooth,
            attack: 0.005,
            decay: 0.15,
            sustain: 0.2,
            release: 0.4,
            baseVolume: 0.18
        ),
        melodyTone: ToneSpec(
            waveform: .square,
            attack: 0.005,
            decay: 0.15,
            sustain: 0.3,
            release: 0.3,
            baseVolume: 0.22
        ),
        reverbMix: 0.25
    )

    static let all: [MoodPreset] = [.drift, .calm, .focus, .groove, .energetic]

    static func preset(for id: MoodPresetID) -> MoodPreset {
        switch id {
        case .drift: .drift
        case .calm: .calm
        case .focus: .focus
        case .groove: .groove
        case .energetic: .energetic
        }
    }
}
