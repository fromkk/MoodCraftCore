/// xorshift64 ベースの再現可能 RNG。テストや決定性の必要なシード値に。
public struct SeedableRNG: RandomNumberGenerator, Sendable {
    private var state: UInt64

    public init(seed: UInt64) {
        self.state = seed != 0 ? seed : 0xDEAD_BEEF_CAFE_BABE
    }

    public mutating func next() -> UInt64 {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }
}
