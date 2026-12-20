import AVFoundation
import Foundation
import SwiftUI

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

    private let synthesizer = AVSpeechSynthesizer()
    private var didConfigureAudioSession = false

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speak(_ text: String, slower: Bool = false) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !isMuted, !trimmed.isEmpty else { return }

        configureAudioSessionIfNeeded()

        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }

        let utterance = AVSpeechUtterance(string: trimmed)
        utterance.voice = preferredVoice()
        utterance.rate = (isSlowMode || slower) ? 0.40 : 0.48
        utterance.pitchMultiplier = 1.04
        utterance.postUtteranceDelay = 0.08

        isSpeaking = true
        synthesizer.speak(utterance)
    }

    func stop() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
    }

    private func preferredVoice() -> AVSpeechSynthesisVoice? {
        AVSpeechSynthesisVoice(language: "en-US")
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
