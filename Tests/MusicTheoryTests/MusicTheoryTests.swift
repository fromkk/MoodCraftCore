import Testing
@testable import MusicTheory

@Suite("PitchClass")
struct PitchClassTests {
    @Test func midiNoteForC4() {
        #expect(PitchClass.c.midiNote(octave: 4) == 60)
    }

    @Test func midiNoteForA4() {
        #expect(PitchClass.a.midiNote(octave: 4) == 69)
    }

    @Test func midiNoteForC0() {
        #expect(PitchClass.c.midiNote(octave: 0) == 12)
    }

    @Test func roundTripPitchClassFromMIDI() {
        for note: MIDINote in [60, 61, 69, 72, 0, 127] {
            let pc = Pitch.pitchClass(of: note)
            let octave = Pitch.octave(of: note)
            #expect(pc.midiNote(octave: octave) == note)
        }
    }
}

@Suite("Scale")
struct ScaleTests {
    @Test func aMinorPentatonicMidiNotes() {
        let scale = Scale(kind: .minorPentatonic, root: .a)
        // A4=69, +3=C5(72), +5=D5(74), +7=E5(76), +10=G5(79)
        #expect(scale.midiNotes(in: 4) == [69, 72, 74, 76, 79])
    }

    @Test func dDorianMidiNotes() {
        let scale = Scale(kind: .dorian, root: .d)
        // D=2, intervals: 0 2 3 5 7 9 10
        // D4=62 → 62, 64, 65, 67, 69, 71, 72
        #expect(scale.midiNotes(in: 4) == [62, 64, 65, 67, 69, 71, 72])
    }

    @Test func cLydianMidiNotes() {
        let scale = Scale(kind: .lydian, root: .c)
        // C=0, intervals: 0 2 4 6 7 9 11
        // C4=60 → 60, 62, 64, 66, 67, 69, 71
        #expect(scale.midiNotes(in: 4) == [60, 62, 64, 66, 67, 69, 71])
    }

    @Test func degreeWrappingAcrossOctaves() {
        let scale = Scale(kind: .dorian, root: .d)
        // 7 度進めれば 1 オクターブ上のルート (D5 = 74)
        #expect(scale.note(atDegree: 7, octave: 4) == 74)
        // -1 度はひとつ下のオクターブの最後の音 (C-flat is at D4 - 2 = 60 in dorian)
        #expect(scale.note(atDegree: -1, octave: 4) == 60)
    }

    @Test func containsScaleNotes() {
        let scale = Scale(kind: .minorPentatonic, root: .a)
        #expect(scale.contains(69))   // A
        #expect(scale.contains(72))   // C
        #expect(!scale.contains(70))  // A#
        #expect(!scale.contains(71))  // B
    }
}

@Suite("Chord")
struct ChordTests {
    @Test func aMinorTriad() {
        let chord = Chord(.a, .minor)
        #expect(chord.symbol == "Am")
        #expect(chord.midiNotes(in: 4) == [69, 72, 76])
    }

    @Test func cMaj7() {
        let chord = Chord(.c, .maj7)
        #expect(chord.symbol == "Cmaj7")
        #expect(chord.midiNotes(in: 4) == [60, 64, 67, 71])
    }

    @Test func containsPitchClass() {
        let chord = Chord(.a, .m7)
        #expect(chord.contains(pitchClass: .a))
        #expect(chord.contains(pitchClass: .c))
        #expect(chord.contains(pitchClass: .e))
        #expect(chord.contains(pitchClass: .g))
        #expect(!chord.contains(pitchClass: .b))
    }

    @Test func rootAndFifth() {
        let chord = Chord(.a, .minor)
        let pair = chord.rootAndFifth(in: 2)
        #expect(pair.root == 45)   // A2
        #expect(pair.fifth == 52)  // E3
    }
}

@Suite("Progression")
struct ProgressionTests {
    @Test func chordCycling() {
        let prog = Progression([
            Chord(.a, .minor),
            Chord(.g, .major),
            Chord(.f, .major),
            Chord(.e, .minor),
        ])
        #expect(prog.totalBars == 4)
        #expect(prog.chord(at: 0).symbol == "Am")
        #expect(prog.chord(at: 3).symbol == "Em")
        #expect(prog.chord(at: 4).symbol == "Am")  // wrap around
        #expect(prog.chord(at: 7).symbol == "Em")
    }

    @Test func barsPerChord() {
        let prog = Progression([Chord(.c, .major), Chord(.g, .major)], barsPerChord: 2)
        #expect(prog.totalBars == 4)
        #expect(prog.chord(at: 0).symbol == "C")
        #expect(prog.chord(at: 1).symbol == "C")
        #expect(prog.chord(at: 2).symbol == "G")
        #expect(prog.chord(at: 3).symbol == "G")
    }
}
