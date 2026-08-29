@preconcurrency import AudioKit
@preconcurrency import AudioKitEX
import Composition
import MoodPresets

@MainActor
public final class ArpeggioVoice {
    private let poly: PolyphonicVoice
    public var output: Node { poly.output }

    public init() {
        poly = PolyphonicVoice(slotCount: 4)
    }

    public func apply(tone: ToneSpec) {
        poly.apply(tone: tone)
    }

    public func handle(_ event: StepEvent) {
        guard let note = event.arpeggioNote else { return }
        // 16 分音符 1 つ分よりやや長くしてレガート感を出す
        let duration = event.stepDurationSeconds * 1.5
        poly.play(midi: note, durationSeconds: duration)
    }
}
