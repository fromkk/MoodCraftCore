public struct Progression: Sendable, Equatable, Hashable {
    public let chords: [Chord]
    public let barsPerChord: Int

    public init(_ chords: [Chord], barsPerChord: Int = 1) {
        precondition(!chords.isEmpty, "Progression must contain at least one chord")
        precondition(barsPerChord >= 1, "barsPerChord must be at least 1")
        self.chords = chords
        self.barsPerChord = barsPerChord
    }

    public var totalBars: Int { chords.count * barsPerChord }

    /// 進行内の `bar` 位置(0-origin、totalBars でループ)に対応するコードを返す。
    public func chord(at bar: Int) -> Chord {
        let normalized = ((bar % totalBars) + totalBars) % totalBars
        let index = normalized / barsPerChord
        return chords[index]
    }

    /// 与えられた `bar` 位置が小節の進行内位置を踏むときに、進行が切り替わったか(=コードが変わったか)を返す。
    public func chordChanged(fromBar previousBar: Int, toBar bar: Int) -> Bool {
        chord(at: previousBar) != chord(at: bar)
    }
}
