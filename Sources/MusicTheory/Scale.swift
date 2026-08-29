public struct Scale: Sendable, Equatable, Hashable {
    public enum Kind: String, Sendable, CaseIterable, Hashable {
        case minorPentatonic
        case majorPentatonic
        case dorian
        case mixolydian
        case lydian

        public var displayName: String {
            switch self {
            case .minorPentatonic: "Minor Pentatonic"
            case .majorPentatonic: "Major Pentatonic"
            case .dorian: "Dorian"
            case .mixolydian: "Mixolydian"
            case .lydian: "Lydian"
            }
        }

        public var intervals: [Semitone] {
            switch self {
            case .minorPentatonic: [0, 3, 5, 7, 10]
            case .majorPentatonic: [0, 2, 4, 7, 9]
            case .dorian: [0, 2, 3, 5, 7, 9, 10]
            case .mixolydian: [0, 2, 4, 5, 7, 9, 10]
            case .lydian: [0, 2, 4, 6, 7, 9, 11]
            }
        }
    }

    public let kind: Kind
    public let root: PitchClass

    public init(kind: Kind, root: PitchClass) {
        self.kind = kind
        self.root = root
    }

    public var intervals: [Semitone] { kind.intervals }

    public var displayName: String { "\(root.symbol) \(kind.displayName)" }

    /// このスケール内の全ての音(指定オクターブ内)を MIDI ノート番号で返す。
    public func midiNotes(in octave: Int) -> [MIDINote] {
        let rootNote = Int(root.midiNote(octave: octave))
        return intervals.map { MIDINote(clamping: rootNote + $0) }
    }

    /// `degree` は 0 から始まるスケール度数。範囲外でも回り込みとオクターブシフトで対応する。
    public func note(atDegree degree: Int, octave: Int) -> MIDINote {
        let count = intervals.count
        let octaveShift = degree >= 0 ? degree / count : -((-degree + count - 1) / count)
        let normalized = ((degree % count) + count) % count
        let rootNote = Int(root.midiNote(octave: octave + octaveShift))
        return MIDINote(clamping: rootNote + intervals[normalized])
    }

    /// MIDI ノートがこのスケールに含まれるピッチクラスかどうか(オクターブ無視)。
    public func contains(_ note: MIDINote) -> Bool {
        let pc = Int(note) % 12
        let rootPC = root.rawValue
        return intervals.contains { ((rootPC + $0) % 12) == pc }
    }

    /// 与えられた MIDI ノートに最も近いスケール度数を返す(ピッチクラス比較、見つからなければ nil)。
    public func degree(of note: MIDINote) -> Int? {
        let pc = Int(note) % 12
        let rootPC = root.rawValue
        return intervals.firstIndex { ((rootPC + $0) % 12) == pc }
    }
}
