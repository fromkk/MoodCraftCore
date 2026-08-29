@preconcurrency import AudioKit
@preconcurrency import AudioKitEX
@preconcurrency import SoundpipeAudioKit
import Foundation
import MoodPresets
import MusicTheory

/// 1 ノート分の発音スロット。`DynamicOscillator + AmplitudeEnvelope + Fader` を内包する。
/// 多声化は `PolyphonicVoice` でこのスロットを束ねて行う。
@MainActor
final class MonoVoiceSlot {
    let oscillator: DynamicOscillator
    let envelope: AmplitudeEnvelope
    let fader: Fader

    private var pendingClose: Task<Void, Never>?

    var output: Node { fader }

    init() {
        oscillator = DynamicOscillator(waveform: Table(.sine), amplitude: 1.0)
        oscillator.start()
        envelope = AmplitudeEnvelope(oscillator)
        fader = Fader(envelope, gain: 0.25)
    }

    func apply(tone: ToneSpec) {
        oscillator.setWaveform(tone.waveform.audioKitTable)
        envelope.attackDuration = AUValue(tone.attack)
        envelope.decayDuration = AUValue(tone.decay)
        envelope.sustainLevel = AUValue(tone.sustain)
        envelope.releaseDuration = AUValue(tone.release)
        fader.gain = AUValue(tone.baseVolume)
    }

    func play(midi: MIDINote, durationSeconds: Double) {
        oscillator.frequency = AUValue(Pitch.frequency(forMIDI: midi))
        envelope.openGate()
        pendingClose?.cancel()
        let env = envelope
        pendingClose = Task { @MainActor in
            try? await Task.sleep(for: .seconds(durationSeconds))
            if Task.isCancelled { return }
            env.closeGate()
        }
    }

    func silence() {
        pendingClose?.cancel()
        envelope.closeGate()
    }
}
