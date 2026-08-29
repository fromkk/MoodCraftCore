import AudioEngine
import Composition
import Foundation
import FoundationModels
import MoodPresets
import Observation

@Observable
@MainActor
final class AICompositionSession {
    enum State: Equatable {
        case idle
        case generating
        case playing
        case evolving
    }

    private(set) var state: State = .idle
    private(set) var currentParameters: AICompositionParameters?
    private(set) var barsUntilEvolution: Int = 0
    private(set) var errorMessage: String?

    private let moodCraftSession: MoodCraftSession
    private var engine: CompositionEngine { moodCraftSession.engine }
    private var graph: AudioGraph { moodCraftSession.graph }

    @ObservationIgnored private var llmSession: LanguageModelSession?
    @ObservationIgnored private var evolutionTask: Task<Void, Never>?

    private let evolutionIntervalBars = 16

    private static let systemInstructions = """
        You are a music composition assistant for a generative ambient music app.
        Generate parameters that create musically coherent, mood-appropriate generative music.
        Music loops continuously with these parameters, so they should feel intentional and immersive.
        Consider the context suggested by the user's description — time of day, activity, emotion, or atmosphere.
        When evolving, use the evolutionNote to describe subtle next steps and make gradual, musical changes.
        """

    init(moodCraftSession: MoodCraftSession) {
        self.moodCraftSession = moodCraftSession
    }

    func start(prompt: String) async {
        state = .generating
        errorMessage = nil
        evolutionTask?.cancel()
        evolutionTask = nil

        let session = LanguageModelSession(instructions: Self.systemInstructions)
        llmSession = session

        do {
            let response = try await session.respond(
                to: "Create generative ambient music for this mood or context: \(prompt)",
                generating: AICompositionParameters.self
            )
            let params = response.content
            currentParameters = params
            applyParameters(params)
            startAudioIfNeeded()
            state = .playing
            scheduleEvolution()
        } catch {
            llmSession = nil
            state = .idle
            errorMessage = error.localizedDescription
        }
    }

    func stop() {
        evolutionTask?.cancel()
        evolutionTask = nil
        llmSession = nil
        state = .idle
        moodCraftSession.stop()
    }

    private func applyParameters(_ params: AICompositionParameters) {
        let preset = params.toMoodPreset()
        engine.bpm = Double(params.bpm)
        engine.setPreset(preset)
    }

    private func startAudioIfNeeded() {
        guard !engine.isPlaying else { return }
        do {
            try graph.start()
            engine.start()
        } catch {
            errorMessage = "オーディオの開始に失敗しました: \(error.localizedDescription)"
        }
    }

    private func scheduleEvolution() {
        evolutionTask?.cancel()
        let startBar = engine.bar
        barsUntilEvolution = evolutionIntervalBars

        evolutionTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let self else { return }
                let elapsed = self.engine.bar - startBar
                let remaining = self.evolutionIntervalBars - elapsed
                self.barsUntilEvolution = max(0, remaining)
                if elapsed >= self.evolutionIntervalBars { break }
                try? await Task.sleep(for: .seconds(0.5), clock: .continuous)
            }
            guard !Task.isCancelled, let self else { return }
            await self.evolve()
        }
    }

    private func evolve() async {
        guard let session = llmSession else { return }
        state = .evolving
        errorMessage = nil

        do {
            let response = try await session.respond(
                to: "Continue evolving the music. Use the evolutionNote from your previous response as guidance. Make gradual, musically interesting changes.",
                generating: AICompositionParameters.self
            )
            let params = response.content
            currentParameters = params
            applyParameters(params)
            state = .playing
            scheduleEvolution()
        } catch {
            state = .playing
            scheduleEvolution()
        }
    }
}
