@preconcurrency import AudioKit
@preconcurrency import AudioKitEX
@preconcurrency import SoundpipeAudioKit
import Composition
import MoodPresets

@MainActor
public final class PercussionVoice {
    // Kick: 60Hz サインのごく短いエンベロープ
    private let kickOsc: DynamicOscillator
    private let kickEnv: AmplitudeEnvelope
    private let kickFader: Fader

    // Shaker: 短いホワイトノイズバースト
    private let shaker: WhiteNoise
    private let shakerEnv: AmplitudeEnvelope
    private let shakerFader: Fader

    private let mixer: Mixer

    public var output: Node { mixer }

    private var pendingKickClose: Task<Void, Never>?
    private var pendingShakerClose: Task<Void, Never>?

    public init() {
        kickOsc = DynamicOscillator(waveform: Table(.sine), frequency: 60, amplitude: 1.0)
        kickOsc.start()
        kickEnv = AmplitudeEnvelope(kickOsc)
        kickEnv.attackDuration = 0.001
        kickEnv.decayDuration = 0.18
        kickEnv.sustainLevel = 0
        kickEnv.releaseDuration = 0.08
        kickFader = Fader(kickEnv, gain: 0.7)

        shaker = WhiteNoise(amplitude: 1.0)
        shaker.start()
        shakerEnv = AmplitudeEnvelope(shaker)
        shakerEnv.attackDuration = 0.001
        shakerEnv.decayDuration = 0.04
        shakerEnv.sustainLevel = 0
        shakerEnv.releaseDuration = 0.02
        shakerFader = Fader(shakerEnv, gain: 0.15)

        mixer = Mixer(kickFader, shakerFader)
    }

    public func apply(velocity: Double) {
        // velocity: 0..1。0 で完全消音。
        kickFader.gain = AUValue(0.7 * velocity)
        shakerFader.gain = AUValue(0.18 * velocity)
    }

    public func handle(_ event: StepEvent) {
        if event.kick {
            triggerKick(durationSeconds: event.stepDurationSeconds * 0.5)
        }
        if event.shaker {
            triggerShaker()
        }
    }

    private func triggerKick(durationSeconds: Double) {
        kickEnv.openGate()
        pendingKickClose?.cancel()
        let env = kickEnv
        pendingKickClose = Task { @MainActor in
            try? await Task.sleep(for: .seconds(durationSeconds))
            if Task.isCancelled { return }
            env.closeGate()
        }
    }

    private func triggerShaker() {
        shakerEnv.openGate()
        pendingShakerClose?.cancel()
        let env = shakerEnv
        pendingShakerClose = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(40))
            if Task.isCancelled { return }
            env.closeGate()
        }
    }
}
