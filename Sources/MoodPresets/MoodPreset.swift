import MusicTheory

public enum MoodPresetID: String, Sendable, CaseIterable, Hashable, Identifiable {
    case drift
    case calm
    case focus
    case groove
    case energetic

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .drift: "Drift"
        case .calm: "Calm"
        case .focus: "Focus"
        case .groove: "Groove"
        case .energetic: "Energetic"
        }
    }
}

public struct MoodPreset: Sendable, Equatable, Hashable, Identifiable {
    public let id: MoodPresetID

    // 音楽理論
    public let scaleKind: Scale.Kind
    public let scaleRoot: PitchClass
    public let progressions: [Progression]

    // テンポ
    public let suggestedBPMRange: ClosedRange<Double>
    public let initialBPM: Double

    // レイヤー密度
    public let droneEnabled: Bool
    public let arpeggioDensity: Double
    public let melodyDensity: Double
    public let percussion: PercussionConfig

    // 音色
    public let droneTone: ToneSpec
    public let arpeggioTone: ToneSpec
    public let melodyTone: ToneSpec

    // 空間処理
    public let reverbMix: Double

    // Voice ごとの基準オクターブ
    public let droneOctave: Int
    public let arpeggioOctave: Int
    public let melodyOctave: Int

    public var displayName: String { id.displayName }

    public var scale: Scale { Scale(kind: scaleKind, root: scaleRoot) }

    public init(
        id: MoodPresetID,
        scaleKind: Scale.Kind,
        scaleRoot: PitchClass,
        progressions: [Progression],
        suggestedBPMRange: ClosedRange<Double>,
        initialBPM: Double,
        droneEnabled: Bool,
        arpeggioDensity: Double,
        melodyDensity: Double,
        percussion: PercussionConfig,
        droneTone: ToneSpec,
        arpeggioTone: ToneSpec,
        melodyTone: ToneSpec,
        reverbMix: Double,
        droneOctave: Int = 2,
        arpeggioOctave: Int = 3,
        melodyOctave: Int = 4
    ) {
        precondition(!progressions.isEmpty, "MoodPreset must have at least one progression")
        precondition((0...1).contains(arpeggioDensity), "arpeggioDensity must be in 0...1")
        precondition((0...1).contains(melodyDensity), "melodyDensity must be in 0...1")
        precondition((0...1).contains(reverbMix), "reverbMix must be in 0...1")
        self.id = id
        self.scaleKind = scaleKind
        self.scaleRoot = scaleRoot
        self.progressions = progressions
        self.suggestedBPMRange = suggestedBPMRange
        self.initialBPM = initialBPM
        self.droneEnabled = droneEnabled
        self.arpeggioDensity = arpeggioDensity
        self.melodyDensity = melodyDensity
        self.percussion = percussion
        self.droneTone = droneTone
        self.arpeggioTone = arpeggioTone
        self.melodyTone = melodyTone
        self.reverbMix = reverbMix
        self.droneOctave = droneOctave
        self.arpeggioOctave = arpeggioOctave
        self.melodyOctave = melodyOctave
    }
}
