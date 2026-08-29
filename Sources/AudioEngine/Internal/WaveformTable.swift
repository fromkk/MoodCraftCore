@preconcurrency import AudioKit
import MoodPresets


extension ToneSpec.Waveform {
    var audioKitTable: Table {
        switch self {
        case .sine: Table(.sine)
        case .triangle: Table(.triangle)
        case .sawtooth: Table(.sawtooth)
        case .square: Table(.square)
        }
    }
}
