import Foundation
import Observation

/// 波形ビジュアライザに渡すリアルタイム音量・スペクトル値。
/// `AudioGraph` が再生中に `FFTTap` から更新する。
@MainActor
@Observable
public final class AudioLevels {
    /// 各バンドの正規化済み振幅(0...1)。低音→高音の順。
    /// 内部で立ち上がり速・減衰遅のスムージング済み。
    public private(set) var bandLevels: [Float]

    /// 全体音量(0...1)。
    public private(set) var amplitude: Float

    public let bandCount: Int

    private let logFreqMin: Double
    private let logFreqMax: Double

    /// 立ち上がり追従率(0..1, 大きいほど速い)
    private let attack: Float = 0.55
    /// 減衰係数(0..1, 大きいほど残像が長い)
    private let decay: Float = 0.82

    public init(
        bandCount: Int = 36,
        minFrequency: Double = 60,
        maxFrequency: Double = 12_000
    ) {
        precondition(bandCount > 0)
        precondition(minFrequency > 0 && maxFrequency > minFrequency)
        self.bandCount = bandCount
        self.bandLevels = Array(repeating: 0, count: bandCount)
        self.amplitude = 0
        self.logFreqMin = log(minFrequency)
        self.logFreqMax = log(maxFrequency)
    }

    /// FFTTap(`isNormalized = false`)から得たパワースペクトル(|complex|²)を対数バンドに集約して
    /// `bandLevels` を 0..1 で更新する。FFT 呼び出し毎にアタック/リリース平滑化を行うため、
    /// 別途タイマー駆動なしで「立ち上がり速・減衰遅」のラジカセ風挙動になる。
    public func update(magnitudes: [Float], sampleRate: Double) {
        let bins = magnitudes.count
        guard bins > 0, sampleRate > 0 else { return }
        let binWidth = sampleRate / Double(bins * 2)
        // パワースペクトル → 振幅(sqrt)→ ゲイン → ソフトクランプ
        let gain: Float = 8

        var next = bandLevels
        for i in 0..<bandCount {
            let freqLo = exp(logFreqMin + (logFreqMax - logFreqMin) * Double(i) / Double(bandCount))
            let freqHi = exp(logFreqMin + (logFreqMax - logFreqMin) * Double(i + 1) / Double(bandCount))
            let binLo = max(0, Int(floor(freqLo / binWidth)))
            let binHi = min(bins - 1, max(binLo, Int(ceil(freqHi / binWidth))))
            var maxV: Float = 0
            for b in binLo...binHi {
                let p = magnitudes[b]
                if p.isFinite, p > maxV { maxV = p }
            }
            let target = min(1.0, sqrt(max(0, maxV)) * gain)
            let prev = next[i]
            if target > prev {
                next[i] = prev + (target - prev) * attack
            } else {
                next[i] = max(target, prev * decay)
            }
        }
        bandLevels = next

        var sum: Float = 0
        for v in next { sum += v }
        amplitude = sum / Float(max(1, bandCount))
    }

    /// 全バンドを 0 にリセット(停止時の表示クリア用)。
    public func reset() {
        bandLevels = Array(repeating: 0, count: bandCount)
        amplitude = 0
    }
}
