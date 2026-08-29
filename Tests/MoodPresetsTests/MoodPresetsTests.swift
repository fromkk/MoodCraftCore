import Testing
import MusicTheory
@testable import MoodPresets

@Suite("MoodPreset shape")
struct MoodPresetShapeTests {
    @Test(arguments: MoodPresetID.allCases)
    func presetForIDIsConsistent(id: MoodPresetID) {
        let preset = MoodPreset.preset(for: id)
        #expect(preset.id == id)
        #expect(!preset.progressions.isEmpty)
        #expect(preset.suggestedBPMRange.contains(preset.initialBPM))
        #expect((0...1).contains(preset.arpeggioDensity))
        #expect((0...1).contains(preset.melodyDensity))
        #expect((0...1).contains(preset.reverbMix))
    }

    @Test(arguments: MoodPresetID.allCases)
    func percussionPatternsHave16Steps(id: MoodPresetID) {
        let preset = MoodPreset.preset(for: id)
        #expect(preset.percussion.kickPattern.count == 16)
        #expect(preset.percussion.shakerPattern.count == 16)
    }

    @Test func allPresetsAreDistinct() {
        let ids = MoodPreset.all.map(\.id)
        #expect(Set(ids).count == ids.count)
    }
}

@Suite("Preset musical defaults")
struct PresetMusicalDefaultsTests {
    @Test func calmUsesMinorPentatonic() {
        #expect(MoodPreset.calm.scaleKind == .minorPentatonic)
    }

    @Test func focusUsesDorian() {
        #expect(MoodPreset.focus.scaleKind == .dorian)
    }

    @Test func energeticUsesLydian() {
        #expect(MoodPreset.energetic.scaleKind == .lydian)
    }

    @Test func densityIncreasesWithEnergy() {
        #expect(MoodPreset.calm.melodyDensity < MoodPreset.focus.melodyDensity)
        #expect(MoodPreset.focus.melodyDensity < MoodPreset.energetic.melodyDensity)
        #expect(MoodPreset.calm.arpeggioDensity < MoodPreset.energetic.arpeggioDensity)
    }
}
