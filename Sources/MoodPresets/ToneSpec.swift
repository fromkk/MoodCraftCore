public struct ToneSpec: Sendable, Equatable, Hashable {
    public enum Waveform: String, Sendable, CaseIterable, Hashable {
        case sine
        case triangle
        case sawtooth
        case square
    }

    public let waveform: Waveform
    public let attack: Double
    public let decay: Double
    public let sustain: Double
    public let release: Double
    public let detuneCents: Double
    public let baseVolume: Double

    public init(
        waveform: Waveform,
        attack: Double,
        decay: Double,
        sustain: Double,
        release: Double,
        detuneCents: Double = 0,
        baseVolume: Double = 0.3
    ) {
        self.waveform = waveform
        self.attack = attack
        self.decay = decay
        self.sustain = sustain
        self.release = release
        self.detuneCents = detuneCents
        self.baseVolume = baseVolume
    }
}

public struct PercussionConfig: Sendable, Equatable, Hashable {
    public let kickPattern: [Bool]
    public let shakerPattern: [Bool]
    public let velocity: Double

    public init(kickPattern: [Bool], shakerPattern: [Bool], velocity: Double) {
        precondition(kickPattern.count == 16, "kickPattern must have 16 steps")
        precondition(shakerPattern.count == 16, "shakerPattern must have 16 steps")
        self.kickPattern = kickPattern
        self.shakerPattern = shakerPattern
        self.velocity = velocity
    }

    public static let silent = PercussionConfig(
        kickPattern: Array(repeating: false, count: 16),
        shakerPattern: Array(repeating: false, count: 16),
        velocity: 0
    )
}
