import Foundation

public typealias Semitone = Int
public typealias MIDINote = UInt8

public enum PitchClass: Int, Sendable, CaseIterable, Hashable {
    case c = 0
    case cSharp = 1
    case d = 2
    case dSharp = 3
    case e = 4
    case f = 5
    case fSharp = 6
    case g = 7
    case gSharp = 8
    case a = 9
    case aSharp = 10
    case b = 11

    public var symbol: String {
        switch self {
        case .c: "C"
        case .cSharp: "C#"
        case .d: "D"
        case .dSharp: "D#"
        case .e: "E"
        case .f: "F"
        case .fSharp: "F#"
        case .g: "G"
        case .gSharp: "G#"
        case .a: "A"
        case .aSharp: "A#"
        case .b: "B"
        }
    }

    public func midiNote(octave: Int) -> MIDINote {
        let value = 12 * (octave + 1) + rawValue
        return MIDINote(clamping: value)
    }
}

public enum Pitch {
    public static func frequency(forMIDI note: MIDINote) -> Double {
        440.0 * pow(2.0, (Double(note) - 69.0) / 12.0)
    }

    public static func pitchClass(of note: MIDINote) -> PitchClass {
        PitchClass(rawValue: Int(note) % 12) ?? .c
    }

    public static func octave(of note: MIDINote) -> Int {
        Int(note) / 12 - 1
    }
}
