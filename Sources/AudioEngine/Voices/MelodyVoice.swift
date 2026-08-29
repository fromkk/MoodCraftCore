@preconcurrency import AudioKit
@preconcurrency import AudioKitEX
import Composition
import MoodPresets

@MainActor
public final class MelodyVoice {
    private let poly: PolyphonicVoice
    public var output: Node { poly.output }

    public init() {
        poly = PolyphonicVoice(slotCount: 3)
    }

    public func apply(tone: ToneSpec) {
        poly.apply(tone: tone)
    }

    public func handle(_ event: StepEvent) {
        guard let note = event.melodyNote else { return }
        // 8 分音符相当(2 ステップ分)を基準に短めで切る
        let duration = event.stepDurationSeconds * 1.8
        poly.play(midi: note, durationSeconds: duration)
    }
}
