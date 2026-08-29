import Testing
import MusicTheory
import MoodPresets
@testable import Composition

@Suite("SeedableRNG")
struct SeedableRNGTests {
    @Test func sameSeedProducesSameSequence() {
        var a = SeedableRNG(seed: 42)
        var b = SeedableRNG(seed: 42)
        let aSeq = (0..<10).map { _ in a.next() }
        let bSeq = (0..<10).map { _ in b.next() }
        #expect(aSeq == bSeq)
    }

    @Test func differentSeedsDiverge() {
        var a = SeedableRNG(seed: 1)
        var b = SeedableRNG(seed: 2)
        let aSeq = (0..<5).map { _ in a.next() }
        let bSeq = (0..<5).map { _ in b.next() }
        #expect(aSeq != bSeq)
    }

    @Test func zeroSeedIsRecoveredToNonZero() {
        var rng = SeedableRNG(seed: 0)
        // 0 シードでも next() が 0 を返し続けない(xorshift が崩壊しない)
        let values = (0..<3).map { _ in rng.next() }
        #expect(!values.allSatisfy { $0 == 0 })
    }
}

@Suite("MelodyEngine")
struct MelodyEngineTests {
    @Test func nextNoteStaysInScale() {
        let scale = Scale(kind: .dorian, root: .d)
        let chord = Chord(.d, .m7)
        var state = MelodyState(currentScaleDegree: 0)
        var rng = SeedableRNG(seed: 99)

        for _ in 0..<200 {
            let note = MelodyEngine.nextNote(
                state: &state,
                scale: scale,
                chord: chord,
                octave: 5,
                rng: &rng
            )
            #expect(scale.contains(note))
        }
    }

    @Test func deterministicWithSameSeed() {
        let scale = Scale(kind: .lydian, root: .c)
        let chord = Chord(.c, .maj7)

        var stateA = MelodyState()
        var stateB = MelodyState()
        var rngA = SeedableRNG(seed: 7)
        var rngB = SeedableRNG(seed: 7)

        let seqA = (0..<20).map { _ in
            MelodyEngine.nextNote(state: &stateA, scale: scale, chord: chord, octave: 5, rng: &rngA)
        }
        let seqB = (0..<20).map { _ in
            MelodyEngine.nextNote(state: &stateB, scale: scale, chord: chord, octave: 5, rng: &rngB)
        }
        #expect(seqA == seqB)
    }
}

@Suite("CompositionEngine setup")
struct CompositionEngineSetupTests {
    @MainActor
    @Test func initialStateMatchesPreset() {
        let engine = CompositionEngine(initialPreset: .focus, seed: 1)
        #expect(engine.currentPreset.id == .focus)
        #expect(engine.bpm == MoodPreset.focus.initialBPM)
        #expect(engine.currentScale == MoodPreset.focus.scale)
        #expect(engine.bar == 0)
        #expect(engine.stepInBar == 0)
        #expect(!engine.isPlaying)
    }

    @MainActor
    @Test func setPresetWhileStoppedAppliesImmediately() {
        let engine = CompositionEngine(initialPreset: .calm, seed: 1)
        engine.setPreset(.energetic)
        #expect(engine.currentPreset.id == .energetic)
        #expect(engine.bpm == MoodPreset.energetic.initialBPM)
    }

    @MainActor
    @Test func bpmCanBeSetWithoutSideEffects() {
        let engine = CompositionEngine(initialPreset: .calm, seed: 1)
        engine.setBPM(120)
        #expect(engine.bpm == 120)
        #expect(engine.currentPreset.id == .calm)
    }
}
