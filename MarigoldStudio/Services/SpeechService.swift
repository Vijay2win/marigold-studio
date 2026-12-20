import AVFoundation
import Foundation
import SwiftUI

/// Ranks installed English voices so the app always speaks with the
/// most natural one available: Premium first, then Enhanced, then the
/// compact default. Siri's own voices are not exposed to apps, so a
/// downloaded Premium voice (Ava, Zoe) is the best an app can use.
/// Pure value logic, unit-tested in MarigoldStudioTests.
enum VoiceRanker {
    struct Candidate: Equatable {
        let identifier: String
        let name: String
        let language: String
        /// AVSpeechSynthesisVoiceQuality raw value: 1 default, 2 enhanced, 3 premium.
        let quality: Int
    }

    /// Warm, clear readers first when quality and locale tie.
    static let preferredNames = ["Ava", "Zoe", "Samantha", "Allison",
                                 "Susan", "Evan", "Nathan", "Tom"]

    static func best(from candidates: [Candidate]) -> Candidate? {
        candidates
            .filter { $0.language.hasPrefix("en") }
            .sorted { score($0) > score($1) }
            .first
    }

    static func score(_ candidate: Candidate) -> Int {
        var score = candidate.quality * 1000
        if candidate.language == "en-US" { score += 100 }
        if let index = preferredNames.firstIndex(of: candidate.name) {
            score += (preferredNames.count - index) * 10
        }
        // Novelty/legacy voices (Fred, Zarvox, ...) rank last.
        if candidate.identifier.contains("super-compact") { score -= 50 }
        return score
    }
}

@MainActor
final class SpeechService: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    @Published var isMuted: Bool = UserDefaults.standard.bool(forKey: "speech.isMuted") {
        didSet {
            UserDefaults.standard.set(isMuted, forKey: "speech.isMuted")
            if isMuted { stop() }
        }
    }
    @Published var isSlowMode: Bool = UserDefaults.standard.bool(forKey: "speech.isSlowMode") {
        didSet {
            UserDefaults.standard.set(isSlowMode, forKey: "speech.isSlowMode")
        }
    }
    @Published private(set) var isSpeaking: Bool = false
    /// Name/quality of the voice currently in use, for the home screen.
    @Published private(set) var voiceName: String = ""
    @Published private(set) var voiceQuality: Int = 1

    /// True when a Premium/Enhanced voice is installed. When false the
    /// home screen offers download instructions for a natural voice.
    var hasNaturalVoice: Bool { voiceQuality >= 2 }

    private let synthesizer = AVSpeechSynthesizer()
    private let kokoro = KokoroSpeechEngine()
    /// Set when Kokoro generation fails once, so later speech goes
    /// straight to the Apple voice instead of retrying silently.
    private var kokoroFailed = false
    /// True when the packaged Kokoro neural voice is in the bundle.
    var hasKokoroVoice: Bool { kokoro.isAvailable }
    var kokoroStatus: String { kokoro.status }
    private var didConfigureAudioSession = false
    private var cachedVoice: AVSpeechSynthesisVoice?
    private var cachedVoiceCount: Int = -1

    override init() {
        super.init()
        synthesizer.delegate = self
        refreshVoice()
        kokoro.preload()
    }

    func speak(_ text: String, slower: Bool = false) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !isMuted, !trimmed.isEmpty else { return }

        configureAudioSessionIfNeeded()

        // Packaged Kokoro neural voice first; Apple voice fallback,
        // including when Kokoro is packaged but generation fails.
        if !kokoroFailed,
           kokoro.speak(trimmed, slower: isSlowMode || slower,
                        onFinish: { [weak self] success in
                            guard let self else { return }
                            if success {
                                self.isSpeaking = false
                            } else {
                                self.kokoroFailed = true
                                self.speakWithAppleVoice(trimmed, slower: slower)
                            }
                        }) {
            if synthesizer.isSpeaking {
                synthesizer.stopSpeaking(at: .immediate)
            }
            isSpeaking = true
            voiceName = "Kokoro"
            voiceQuality = 4
            return
        }

        speakWithAppleVoice(trimmed, slower: slower)
    }

    private func speakWithAppleVoice(_ trimmed: String, slower: Bool) {
        guard !isMuted else { isSpeaking = false; return }
        refreshVoice()  // picks up a voice downloaded since last launch

        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }

        let utterance = AVSpeechUtterance(string: trimmed)
        utterance.voice = cachedVoice
        utterance.rate = (isSlowMode || slower) ? 0.38 : 0.47
        utterance.pitchMultiplier = 1.0
        utterance.postUtteranceDelay = 0.08
        // Respect VoiceOver/Spoken Content settings when they are on.
        utterance.prefersAssistiveTechnologySettings = true

        isSpeaking = true
        synthesizer.speak(utterance)
    }

    func stop() {
        kokoro.stop()
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
    }

    /// Re-scan installed voices only when the count changed (a new
    /// voice was downloaded in Settings), then cache the best one.
    func refreshVoice() {
        let voices = AVSpeechSynthesisVoice.speechVoices()
        guard voices.count != cachedVoiceCount else { return }
        cachedVoiceCount = voices.count

        let candidates = voices.map {
            VoiceRanker.Candidate(identifier: $0.identifier,
                                  name: $0.name,
                                  language: $0.language,
                                  quality: $0.quality.rawValue)
        }
        if let best = VoiceRanker.best(from: candidates),
           let voice = voices.first(where: { $0.identifier == best.identifier }) {
            cachedVoice = voice
            voiceName = voice.name
            voiceQuality = voice.quality.rawValue
        } else {
            cachedVoice = AVSpeechSynthesisVoice(language: "en-US")
            voiceName = cachedVoice?.name ?? ""
            voiceQuality = cachedVoice?.quality.rawValue ?? 1
        }
    }

    private func configureAudioSessionIfNeeded() {
        guard !didConfigureAudioSession else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
            try session.setActive(true)
            didConfigureAudioSession = true
        } catch {
            // Audio session setup can fail in headless simulator environments; keep speaking gracefully.
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isSpeaking = true
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isSpeaking = false
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isSpeaking = false
        }
    }
}
