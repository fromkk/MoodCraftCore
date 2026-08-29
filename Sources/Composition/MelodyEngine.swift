import Foundation
import MusicTheory

public struct MelodyState: Sendable, Equatable, Hashable {
    public var currentScaleDegree: Int

    public init(currentScaleDegree: Int = 0) {
        self.currentScaleDegree = currentScaleDegree
    }
}

public enum MelodyEngine {
    /// 現在のスケール度数からランダムウォークで次の音を選ぶ。
    /// - 候補は ±1〜3 度
    /// - 重み: 距離が近いほど大、コードトーン一致で 2.5 倍ブースト
    /// - 度数は ±1 オクターブ(`-count..count`)に収まるようクランプし、
    ///   長時間再生での流出と MIDI 範囲外を防ぐ。
    public static func nextNote(
        state: inout MelodyState,
        scale: Scale,
        chord: Chord,
        octave: Int,
        rng: inout some RandomNumberGenerator
    ) -> MIDINote {
        let count = scale.intervals.count
        let lowerBound = -count
        let upperBound = count + count - 1   // +2 オクターブ近く
        let candidates = (-3...3).map { delta -> Int in
            min(max(state.currentScaleDegree + delta, lowerBound), upperBound)
        }
        let weights: [Double] = candidates.map { degree in
            let note = scale.note(atDegree: degree, octave: octave)
            let isChordTone = chord.contains(midi: note)
            let distance = abs(degree - state.currentScaleDegree)
            let smoothness = exp(-Double(distance) * 0.45)
            return smoothness * (isChordTone ? 2.5 : 1.0)
        }

        let chosenIndex = weightedPick(weights: weights, rng: &rng)
        let newDegree = candidates[chosenIndex]
        state.currentScaleDegree = newDegree
        return scale.note(atDegree: newDegree, octave: octave)
    }

    private static func weightedPick(weights: [Double], rng: inout some RandomNumberGenerator) -> Int {
        let total = weights.reduce(0, +)
        guard total > 0 else { return 0 }
        var pick = Double.random(in: 0..<total, using: &rng)
        for (i, w) in weights.enumerated() {
            pick -= w
            if pick < 0 { return i }
        }
        return weights.count - 1
    }
}

