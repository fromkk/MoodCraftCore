@preconcurrency import AudioKit
@preconcurrency import AudioKitEX
import MoodPresets
import MusicTheory

/// `MonoVoiceSlot` を N 個束ねた多声 Voice。ノート発火時にラウンドロビンでスロットを割り当てる。
@MainActor
final class PolyphonicVoice {
    private let slots: [MonoVoiceSlot]
    private var nextSlotIndex: Int = 0
    let mixer: Mixer

    var output: Node { mixer }

    init(slotCount: Int) {
        let s = (0..<slotCount).map { _ in MonoVoiceSlot() }
        slots = s
        mixer = Mixer(s.map(\.output))
    }

    func apply(tone: ToneSpec) {
        for slot in slots { slot.apply(tone: tone) }
    }

    func play(midi: MIDINote, durationSeconds: Double) {
        let slot = slots[nextSlotIndex]
        nextSlotIndex = (nextSlotIndex + 1) % slots.count
        slot.play(midi: midi, durationSeconds: durationSeconds)
    }

    func silenceAll() {
        for slot in slots { slot.silence() }
    }
}
