import Foundation
import Observation
import MusicTheory
import MoodPresets

public typealias StepHandler = @MainActor (StepEvent) -> Void

/// 作曲ロジックの中央コーディネータ。
///
/// - 現在のプリセット / コード進行 / BPM / ステップ位置を保持する単一のソース。
/// - 各ステップで `StepEvent` を発行し、登録された handler(= AudioEngine の Voice 群)に配布する。
/// - スレッド: 全て `@MainActor`。詳細は ADR 0003 / ADR 0006。
@MainActor
@Observable
public final class CompositionEngine {

    public private(set) var isPlaying: Bool = false
    public private(set) var bar: Int = 0
    public private(set) var stepInBar: Int = 0
    public private(set) var currentChord: Chord
    public private(set) var currentScale: Scale
    public private(set) var currentPreset: MoodPreset

    /// 40 - 160 BPM。範囲外チェックは UI スライダー側で行う前提。
    public var bpm: Double

    @ObservationIgnored
    private var pendingPreset: MoodPreset?
    @ObservationIgnored
    private var currentProgression: Progression
    @ObservationIgnored
    private var barInProgression: Int = 0
    @ObservationIgnored
    private var absoluteStep: Int = 0
    @ObservationIgnored
    private var melodyState: MelodyState = .init(currentScaleDegree: 0)
    @ObservationIgnored
    private var lastEmittedChord: Chord?
    @ObservationIgnored
    private var rng: SeedableRNG

    @ObservationIgnored
    private var scheduler: Scheduler?
    @ObservationIgnored
    private var handlers: [(id: UUID, handler: StepHandler)] = []

    public init(initialPreset: MoodPreset = .calm, seed: UInt64 = 0xCAFE_F00D) {
        self.currentPreset = initialPreset
        self.currentProgression = initialPreset.progressions[0]
        self.currentScale = initialPreset.scale
        self.currentChord = initialPreset.progressions[0].chord(at: 0)
        self.bpm = initialPreset.initialBPM
        self.rng = SeedableRNG(seed: seed)
    }

    // MARK: - Lifecycle

    public func start() {
        guard !isPlaying else { return }
        absoluteStep = 0
        bar = 0
        stepInBar = 0
        barInProgression = 0
        lastEmittedChord = nil
        melodyState = .init(currentScaleDegree: 0)
        currentChord = currentProgression.chord(at: 0)

        let scheduler = Scheduler(
            stepDurationProvider: { [weak self] in self?.stepDurationSeconds() ?? 0.125 },
            onTick: { [weak self] in self?.tick() }
        )
        scheduler.start()
        self.scheduler = scheduler
        isPlaying = true
    }

    public func stop() {
        scheduler?.stop()
        scheduler = nil
        isPlaying = false
    }

    // MARK: - Public mutators

    /// プリセットを切り替える。
    /// - 再生中: 次の小節境界で適用される(pending)。
    /// - 停止中: 即時適用。BPM はプリセットの `initialBPM` で上書きされる(再生開始前なので)。
    public func setPreset(_ preset: MoodPreset) {
        if isPlaying {
            pendingPreset = preset
        } else {
            applyPreset(preset, resetBPM: true)
        }
    }

    public func setBPM(_ value: Double) {
        bpm = value
    }

    // MARK: - Step handlers

    @discardableResult
    public func addHandler(_ handler: @escaping StepHandler) -> UUID {
        let id = UUID()
        handlers.append((id, handler))
        return id
    }

    public func removeHandler(id: UUID) {
        handlers.removeAll { $0.id == id }
    }

    // MARK: - Tick

    private func tick() {
        let stepInBar = absoluteStep % 16
        let bar = absoluteStep / 16

        // 小節境界: pending プリセット適用 or 進行を進める
        if stepInBar == 0 && absoluteStep > 0 {
            if let pending = pendingPreset {
                applyPreset(pending, resetBPM: false)
                pendingPreset = nil
            } else {
                advanceProgression()
            }
        }

        let chord = currentProgression.chord(at: barInProgression)
        let isFirstStep = (absoluteStep == 0)
        let chordChanged = isFirstStep || chord != lastEmittedChord
        lastEmittedChord = chord

        // 各レイヤー用ノート生成
        let droneRefresh: DroneRefresh? = {
            guard currentPreset.droneEnabled, chordChanged else { return nil }
            let (root, fifth) = chord.rootAndFifth(in: currentPreset.droneOctave)
            return DroneRefresh(rootMIDI: root, fifthMIDI: fifth)
        }()

        let arpNote = generateArpeggioNote(stepInBar: stepInBar, chord: chord)
        let melNote = generateMelodyNote(chord: chord)
        let percussion = currentPreset.percussion
        let kick = percussion.kickPattern[stepInBar]
        let shaker = percussion.shakerPattern[stepInBar]

        let event = StepEvent(
            absoluteStep: absoluteStep,
            bar: bar,
            stepInBar: stepInBar,
            preset: currentPreset,
            scale: currentScale,
            chord: chord,
            bpm: bpm,
            stepDurationSeconds: stepDurationSeconds(),
            droneRefresh: droneRefresh,
            arpeggioNote: arpNote,
            melodyNote: melNote,
            kick: kick,
            shaker: shaker
        )

        // UI 反映用の published state を更新
        self.bar = bar
        self.stepInBar = stepInBar
        self.currentChord = chord

        // Listener へ配布
        for entry in handlers {
            entry.handler(event)
        }

        absoluteStep += 1
    }

    // MARK: - Helpers

    private func stepDurationSeconds() -> TimeInterval {
        // 16 分音符基準。`bpm` は 4 分音符の毎分発生数。
        60.0 / bpm / 4.0
    }

    private func applyPreset(_ preset: MoodPreset, resetBPM: Bool) {
        currentPreset = preset
        currentProgression = preset.progressions[0]
        currentScale = preset.scale
        barInProgression = 0
        melodyState.currentScaleDegree = 0
        if resetBPM {
            bpm = preset.initialBPM
        }
    }

    private func advanceProgression() {
        barInProgression += 1
        if barInProgression >= currentProgression.totalBars {
            barInProgression = 0
            currentProgression = pickNextProgression()
        }
    }

    private func pickNextProgression() -> Progression {
        let pool = currentPreset.progressions
        if pool.count <= 1 { return pool[0] }
        // 直前と違うものを優先(連続同一を避ける軽い多様性)
        let candidates = pool.filter { $0 != currentProgression }
        let idx = Int.random(in: 0..<candidates.count, using: &rng)
        return candidates[idx]
    }

    private func generateArpeggioNote(stepInBar: Int, chord: Chord) -> MIDINote? {
        guard Double.random(in: 0..<1, using: &rng) < currentPreset.arpeggioDensity else {
            return nil
        }
        let chordTones = chord.intervals
        let toneIdx = stepInBar % chordTones.count
        // 偶数小節サイクルでオクターブを 1 段上げる(動きをつけるため)
        let octaveShift = (stepInBar / chordTones.count) % 2
        let baseOctave = currentPreset.arpeggioOctave + octaveShift
        let rootNote = Int(chord.root.midiNote(octave: baseOctave))
        return MIDINote(clamping: rootNote + chordTones[toneIdx])
    }

    private func generateMelodyNote(chord: Chord) -> MIDINote? {
        guard Double.random(in: 0..<1, using: &rng) < currentPreset.melodyDensity else {
            return nil
        }
        return MelodyEngine.nextNote(
            state: &melodyState,
            scale: currentScale,
            chord: chord,
            octave: currentPreset.melodyOctave,
            rng: &rng
        )
    }
}
