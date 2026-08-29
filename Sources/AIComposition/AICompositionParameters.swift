import FoundationModels

@Generable
enum AIScaleKind {
    case minorPentatonic
    case majorPentatonic
    case dorian
    case mixolydian
    case lydian
}

@Generable
enum AIScaleRoot {
    case c
    case cSharp
    case d
    case dSharp
    case e
    case f
    case fSharp
    case g
    case gSharp
    case a
    case aSharp
    case b
}

@Generable
enum AIBasePreset {
    case drift
    case calm
    case focus
    case groove
    case energetic
}

@Generable
struct AICompositionParameters {
    @Guide(description: "Scale type for the composition's harmony")
    var scaleKind: AIScaleKind

    @Guide(description: "Root note of the scale")
    var scaleRoot: AIScaleRoot

    @Guide(description: "Tempo in BPM. Must be between 50 and 140.")
    var bpm: Int

    @Guide(description: "Overall activity level: 0.0 is very sparse and minimal, 1.0 is very dense and active. Controls how often melody and arpeggio notes play.")
    var activityLevel: Double

    @Guide(description: "Spaciousness and reverb amount: 0.0 is dry and intimate, 1.0 is very spacious and dreamy.")
    var spaciousness: Double

    @Guide(description: "Whether to include a sustained drone bass layer for depth.")
    var droneEnabled: Bool

    @Guide(description: "The rhythmic mood template that determines chord progressions and percussion patterns.")
    var basePreset: AIBasePreset

    @Guide(description: "A short note about how the music should evolve in the next generation, for musical continuity.")
    var evolutionNote: String
}
