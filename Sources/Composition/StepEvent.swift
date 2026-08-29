import MusicTheory
import MoodPresets

public struct DroneRefresh: Sendable, Equatable, Hashable {
    public let rootMIDI: MIDINote
    public let fifthMIDI: MIDINote
}

/// 1 ステップごとに `CompositionEngine` から発行されるイベント。
/// AudioEngine 側の各 Voice はこの中から自身の役割の情報を読み出して発音する。
public struct StepEvent: Sendable, Equatable, Hashable {
    public let absoluteStep: Int
    public let bar: Int
    public let stepInBar: Int           // 0..<16
    public let preset: MoodPreset
    public let scale: Scale
    public let chord: Chord
    public let bpm: Double
    public let stepDurationSeconds: Double

    /// コードが変わったタイミング(あるいは初回)で値が入る。Drone を再発音すべき。
    public let droneRefresh: DroneRefresh?
    /// このステップで Arpeggio が鳴らすべきノート(nil = 休符)。
    public let arpeggioNote: MIDINote?
    /// このステップで Melody が鳴らすべきノート(nil = 休符)。
    public let melodyNote: MIDINote?
    /// このステップでキックを鳴らすか。
    public let kick: Bool
    /// このステップでシェイカーを鳴らすか。
    public let shaker: Bool

    public var isBarBoundary: Bool { stepInBar == 0 }
    public var isBeat: Bool { stepInBar % 4 == 0 }
}
