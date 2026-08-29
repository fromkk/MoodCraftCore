@preconcurrency import AudioKit
@preconcurrency import AudioKitEX
@preconcurrency import SoundpipeAudioKit
import Composition
import MoodPresets
import MusicTheory

/// コードのルートと 5 度を低音域で持続させる Voice。
/// コードが変わった瞬間(`StepEvent.droneRefresh != nil`)に周波数を切り替える。
@MainActor
public final class DroneVoice {
    private let rootOsc: DynamicOscillator
    private let fifthOsc: DynamicOscillator
    private let rootFader: Fader
    private let fifthFader: Fader
    private let mixer: Mixer

    public var output: Node { mixer }

    public init() {
        rootOsc = DynamicOscillator(waveform: Table(.sine), amplitude: 1.0)
        fifthOsc = DynamicOscillator(waveform: Table(.sine), amplitude: 1.0)
        rootOsc.start()
        fifthOsc.start()
        rootFader = Fader(rootOsc, gain: 0)
        fifthFader = Fader(fifthOsc, gain: 0)
        mixer = Mixer(rootFader, fifthFader)
    }

    public func apply(tone: ToneSpec) {
        rootOsc.setWaveform(tone.waveform.audioKitTable)
        fifthOsc.setWaveform(tone.waveform.audioKitTable)
        rootFader.gain = AUValue(tone.baseVolume)
        fifthFader.gain = AUValue(tone.baseVolume * 0.7)
    }

    public func handle(_ event: StepEvent) {
        guard let refresh = event.droneRefresh else { return }
        rootOsc.frequency = AUValue(Pitch.frequency(forMIDI: refresh.rootMIDI))
        fifthOsc.frequency = AUValue(Pitch.frequency(forMIDI: refresh.fifthMIDI))
    }

    public func silence() {
        rootFader.gain = 0
        fifthFader.gain = 0
    }
}
