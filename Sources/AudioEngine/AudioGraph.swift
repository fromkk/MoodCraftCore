@preconcurrency import AudioKit
@preconcurrency import AudioKitEX
import AVFoundation
import Composition
import MoodPresets
import MusicTheory
import OSLog

/// AudioKit ベースの 4 レイヤー音源グラフ。
///
/// 構成:
/// ```
/// [Drone] ─┐
/// [Arpeggio] ┤
/// [Melody]   ├─► Mixer ─► Reverb ─► engine.output
/// [Percussion] ┘
/// ```
///
/// `CompositionEngine` の handler に `handle(_:)` を登録することで、
/// 各 step の発音を自動的にこのグラフが行う。
@MainActor
public final class AudioGraph {

    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "MoodCraft", category: "AudioGraph")

    private let engine: AudioKit.AudioEngine

    public let drone: DroneVoice
    public let arpeggio: ArpeggioVoice
    public let melody: MelodyVoice
    public let percussion: PercussionVoice

    private let mixer: Mixer
    private let reverb: Reverb
    private let masterFader: Fader

    /// 波形ビジュアライザ用のリアルタイムスペクトル/音量。
    public let levels: AudioLevels

    private var fftTap: FFTTap?
    private var lastAppliedPresetID: MoodPresetID?

    public private(set) var isRunning: Bool = false

    private var notificationObservers: [NSObjectProtocol] = []

    @ObservationIgnored private var fadeTask: Task<Void, Never>?
    private let defaultGain: AUValue = 0.85

    public init() {
        engine = AudioKit.AudioEngine()
        let drone = DroneVoice()
        let arpeggio = ArpeggioVoice()
        let melody = MelodyVoice()
        let percussion = PercussionVoice()
        self.drone = drone
        self.arpeggio = arpeggio
        self.melody = melody
        self.percussion = percussion

        mixer = Mixer(drone.output, arpeggio.output, melody.output, percussion.output)
        reverb = Reverb(mixer)
        reverb.dryWetMix = 0.3
        masterFader = Fader(reverb, gain: 0.85)
        engine.output = masterFader

        levels = AudioLevels(bandCount: 36)

        registerNotificationObservers()
    }

    // 注: AudioGraph はアプリ寿命相当(MoodCraftSession から強参照)のため deinit でのオブザーバー解除は不要。
    // 各 observer は `[weak self]` で self を保持しないため、仮に解放されても循環参照は発生しない。

    public func start() throws {
        // フェードアウト中に再生が呼ばれた場合はフェードをキャンセルしてゲインを復元
        fadeTask?.cancel()
        fadeTask = nil
        masterFader.gain = defaultGain
        guard !isRunning else { return }
        try configureAudioSession()
        try engine.start()
        attachFFTTap()
        isRunning = true
    }

    public func stop() {
        fadeTask?.cancel()
        fadeTask = nil
        guard isRunning else { return }
        detachFFTTap()
        engine.stop()
        deactivateAudioSession()
        isRunning = false
        levels.reset()
        masterFader.gain = defaultGain
    }

    /// 指定秒数かけてフェードアウトしてからエンジンを停止する。
    /// フェード中に `start()` が呼ばれた場合はフェードをキャンセルして再生を継続する。
    public func stopWithFade(duration: TimeInterval = 2.0) {
        guard isRunning else { return }
        // 論理的な停止を即時反映(UI・CompositionEngine は既に止まっている前提)
        isRunning = false
        detachFFTTap()
        levels.reset()

        let steps = 40
        let stepInterval = duration / Double(steps)
        let startGain = masterFader.gain

        fadeTask = Task { [weak self] in
            for i in 1...steps {
                try? await Task.sleep(for: .seconds(stepInterval), clock: .continuous)
                guard !Task.isCancelled, let self else { return }
                let progress = Double(i) / Double(steps)
                // イーズアウト: 終盤で急激に落とす
                let eased = 1.0 - (progress * progress)
                self.masterFader.gain = AUValue(Double(startGain) * eased)
            }
            guard !Task.isCancelled, let self else { return }
            self.engine.stop()
            self.deactivateAudioSession()
            self.masterFader.gain = self.defaultGain
            self.fadeTask = nil
        }
    }

    // MARK: - FFT tap

    private func attachFFTTap() {
        let outputFormat = engine.avEngine.outputNode.outputFormat(forBus: 0)
        let sampleRate = outputFormat.sampleRate > 0 ? outputFormat.sampleRate : 44_100
        let levels = self.levels
        let tap = FFTTap(masterFader, bufferSize: 1024) { magnitudes in
            // FFTTap は callbackQueue: .main(デフォルト)で呼ばれるためメインスレッド上にいる。
            MainActor.assumeIsolated {
                levels.update(magnitudes: magnitudes, sampleRate: sampleRate)
            }
        }
        tap.isNormalized = false
        tap.start()
        fftTap = tap
    }

    private func detachFFTTap() {
        fftTap?.stop()
        fftTap = nil
    }

    /// 与えられたプリセットの音色・密度・リバーブ量を反映する。
    /// 直前と同じプリセット ID なら no-op。
    public func apply(preset: MoodPreset) {
        guard preset.id != lastAppliedPresetID else { return }
        drone.apply(tone: preset.droneTone)
        arpeggio.apply(tone: preset.arpeggioTone)
        melody.apply(tone: preset.melodyTone)
        percussion.apply(velocity: preset.percussion.velocity)
        reverb.dryWetMix = AUValue(preset.reverbMix)
        lastAppliedPresetID = preset.id
    }

    /// `CompositionEngine` から渡される StepEvent を各 Voice にディスパッチ。
    public func handle(_ event: StepEvent) {
        apply(preset: event.preset)
        drone.handle(event)
        arpeggio.handle(event)
        melody.handle(event)
        percussion.handle(event)
    }

    /// `CompositionEngine.addHandler` に渡せる closure を返す。
    public var stepHandler: StepHandler {
        { [weak self] event in self?.handle(event) }
    }

    // MARK: - AVAudioSession

    private func configureAudioSession() throws {
        #if os(iOS) || os(tvOS) || os(visionOS)
        let session = AVAudioSession.sharedInstance()
        // Now Playing(ロック画面コントロール)に主として表示されるためには、
        // `.mixWithOthers` を外して当アプリを主オーディオソースにする必要がある。
        try session.setCategory(.playback, mode: .default, options: [])
        try session.setActive(true, options: [])
        #endif
    }

    private func deactivateAudioSession() {
        #if os(iOS) || os(tvOS) || os(visionOS)
        try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
        #endif
    }

    // MARK: - Route change & interruption handling

    /// 出力デバイス切替(AirPlay / Bluetooth / 内蔵スピーカー)や電話などの中断で
    /// AVAudioEngine が暗黙的に停止するため、各通知を購読して再起動する。
    private func registerNotificationObservers() {
        let center = NotificationCenter.default

        // AVAudioEngine の構成が変化した(= ルート切替・サンプルレート変更等で内部停止)
        notificationObservers.append(center.addObserver(
            forName: .AVAudioEngineConfigurationChange,
            object: engine.avEngine,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.handleEngineConfigurationChange()
            }
        })

        #if os(iOS) || os(tvOS) || os(visionOS)
        // 中断(電話、Siri、他アプリの優先音声)
        notificationObservers.append(center.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: AVAudioSession.sharedInstance(),
            queue: .main
        ) { [weak self] notification in
            // Notification は Sendable でないため、必要な値を Sendable な型に抽出してから main actor へ渡す
            let typeRaw = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
            let optionsRaw = notification.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt
            MainActor.assumeIsolated {
                self?.handleAudioSessionInterruption(typeRaw: typeRaw, optionsRaw: optionsRaw)
            }
        })
        #endif
    }

    private func handleEngineConfigurationChange() {
        guard isRunning else { return }
        do {
            // AudioKit.AudioEngine.start() は内部 AVAudioEngine を再起動する。
            try engine.start()
        } catch {
            logger.error("Failed to restart engine after configuration change: \(error)")
        }
    }

    #if os(iOS) || os(tvOS) || os(visionOS)
    private func handleAudioSessionInterruption(typeRaw: UInt?, optionsRaw: UInt?) {
        guard let typeRaw, let type = AVAudioSession.InterruptionType(rawValue: typeRaw) else { return }

        switch type {
        case .began:
            // システムが既にエンジンを止めている。状態は維持(再開時に復元する)。
            break
        case .ended:
            guard isRunning else { return }
            let options = AVAudioSession.InterruptionOptions(rawValue: optionsRaw ?? 0)
            guard options.contains(.shouldResume) else { return }
            do {
                try AVAudioSession.sharedInstance().setActive(true, options: [])
                try engine.start()
            } catch {
                logger.error("Failed to resume after interruption: \(error)")
            }
        @unknown default:
            break
        }
    }
    #endif
}
