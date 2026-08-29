import Foundation

/// `DispatchSourceTimer` を `DispatchQueue.main` 上で 5 ms 間隔発火し、
/// `stepDurationProvider()` で計算した次ステップの時刻に達するごとに `onTick` を呼ぶ。
///
/// 詳細は ADR 0006 を参照。
@MainActor
public final class Scheduler {
    private var timer: DispatchSourceTimer?
    private var nextStepTime: DispatchTime = .now()
    private let stepDurationProvider: () -> TimeInterval
    private let onTick: () -> Void

    public private(set) var isRunning: Bool = false

    /// `safety` のクランプ閾値。1 fire で発火させる最大ステップ数。
    private let maxStepsPerFire = 4

    public init(
        stepDurationProvider: @escaping () -> TimeInterval,
        onTick: @escaping () -> Void
    ) {
        self.stepDurationProvider = stepDurationProvider
        self.onTick = onTick
    }

    deinit {
        timer?.cancel()
    }

    public func start() {
        guard !isRunning else { return }
        nextStepTime = .now()
        let t = DispatchSource.makeTimerSource(queue: .main)
        t.schedule(deadline: .now(), repeating: .milliseconds(5), leeway: .milliseconds(1))
        t.setEventHandler { [weak self] in
            MainActor.assumeIsolated {
                self?.fire()
            }
        }
        t.resume()
        timer = t
        isRunning = true
    }

    public func stop() {
        timer?.cancel()
        timer = nil
        isRunning = false
    }

    private func fire() {
        var safety = maxStepsPerFire
        let now = DispatchTime.now()
        while now >= nextStepTime, safety > 0 {
            onTick()
            let stepSeconds = stepDurationProvider()
            let nanos = Int(stepSeconds * 1_000_000_000)
            nextStepTime = nextStepTime + .nanoseconds(nanos)
            safety -= 1
        }
        if safety == 0 {
            // 大きく遅延した — ここから仕切り直し
            nextStepTime = .now()
        }
    }
}
