public struct Chord: Sendable, Equatable, Hashable {
    public enum Quality: String, Sendable, CaseIterable, Hashable {
        case major
        case minor
        case maj7
        case m7
        case dom7
        case sus2
        case sus4
        case dim
        case aug

        public var intervals: [Semitone] {
            switch self {
            case .major: [0, 4, 7]
            case .minor: [0, 3, 7]
            case .maj7: [0, 4, 7, 11]
            case .m7: [0, 3, 7, 10]
            case .dom7: [0, 4, 7, 10]
            case .sus2: [0, 2, 7]
            case .sus4: [0, 5, 7]
            case .dim: [0, 3, 6]
            case .aug: [0, 4, 8]
            }
        }

        public var symbolSuffix: String {
            switch self {
            case .major: ""
            case .minor: "m"
            case .maj7: "maj7"
            case .m7: "m7"
            case .dom7: "7"
            case .sus2: "sus2"
            case .sus4: "sus4"
            case .dim: "dim"
            case .aug: "aug"
            }
        }
    }

    public let root: PitchClass
    public let quality: Quality

    public init(_ root: PitchClass, _ quality: Quality) {
        self.root = root
        self.quality = quality
    }

    public var intervals: [Semitone] { quality.intervals }

    public var symbol: String { "\(root.symbol)\(quality.symbolSuffix)" }

    public func midiNotes(in octave: Int) -> [MIDINote] {
        let rootNote = Int(root.midiNote(octave: octave))
        return intervals.map { MIDINote(clamping: rootNote + $0) }
    }

    public var pitchClasses: [PitchClass] {
        intervals.map { interval in
            let pc = (root.rawValue + interval) % 12
            return PitchClass(rawValue: pc) ?? .c
        }
    }

    public func contains(pitchClass pc: PitchClass) -> Bool {
        pitchClasses.contains(pc)
    }

    public func contains(midi note: MIDINote) -> Bool {
        contains(pitchClass: Pitch.pitchClass(of: note))
    }

    /// このコードの「ルートと 5 度」を低音域で返す(ドローン用)。
    public func rootAndFifth(in octave: Int) -> (root: MIDINote, fifth: MIDINote) {
        let rootNote = root.midiNote(octave: octave)
        let fifth = MIDINote(clamping: Int(rootNote) + 7)
        return (rootNote, fifth)
    }
}
