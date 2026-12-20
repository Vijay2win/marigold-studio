import AVFoundation
import Foundation

/// Packaged Kokoro neural voice (Apache-2.0), run on-device by
/// sherpa-onnx. Model files live in the app bundle under Kokoro/
/// (fetched by scripts/fetch-voice.sh, not stored in git).
/// If anything is missing or fails, SpeechService falls back to
/// the Apple voice, so speech never breaks.
final class KokoroSpeechEngine {
    private var tts: SherpaOnnxOfflineTtsWrapper?
    private var player: AVAudioPlayer?
    private let queue = DispatchQueue(label: "kokoro.tts", qos: .userInitiated)
    private var generation = 0

    /// Warm female reader (af_heart in Kokoro en-v0_19 voice list).
    static let speakerId = 3

    var isAvailable: Bool { Self.modelPaths() != nil }

    private static func modelPaths() -> (model: String, voices: String,
                                         tokens: String, lexicon: String)? {
        func path(_ name: String, _ ext: String) -> String? {
            Bundle.main.path(forResource: name, ofType: ext, inDirectory: "Kokoro")
                ?? Bundle.main.path(forResource: name, ofType: ext)
        }
        guard let model = path("model.int8", "onnx"),
              let voices = path("voices", "bin"),
              let tokens = path("tokens", "txt"),
              let lexicon = path("lexicon-en-us", "txt") else {
            return nil
        }
        return (model, voices, tokens, lexicon)
    }

    private func loadIfNeeded() -> SherpaOnnxOfflineTtsWrapper? {
        if let tts { return tts }
        guard let paths = Self.modelPaths() else { return nil }
        let kokoro = sherpaOnnxOfflineTtsKokoroModelConfig(
            model: paths.model,
            voices: paths.voices,
            tokens: paths.tokens,
            lexicon: paths.lexicon)
        let modelConfig = sherpaOnnxOfflineTtsModelConfig(
            kokoro: kokoro, numThreads: 4, debug: 0)
        var config = sherpaOnnxOfflineTtsConfig(model: modelConfig)
        let engine = SherpaOnnxOfflineTtsWrapper(config: &config)
        tts = engine
        return engine
    }

    /// Speak with Kokoro. Returns false when the model is not
    /// packaged, so the caller can use the Apple voice instead.
    @discardableResult
    func speak(_ text: String, slower: Bool,
               onFinish: @escaping () -> Void) -> Bool {
        guard isAvailable else { return false }
        generation += 1
        let token = generation
        player?.stop()
        queue.async { [weak self] in
            guard let self, let engine = self.loadIfNeeded() else {
                DispatchQueue.main.async { onFinish() }
                return
            }
            var genConfig = SherpaOnnxGenerationConfigSwift()
            genConfig.sid = Self.speakerId
            genConfig.speed = slower ? 0.82 : 1.0
            genConfig.silenceScale = 0.2
            let audio = engine.generateWithConfig(
                text: text, config: genConfig, callback: nil, arg: nil)
            let samples = audio.samples
            let sampleRate = Int(audio.sampleRate)
            guard !samples.isEmpty, sampleRate > 0 else {
                DispatchQueue.main.async { onFinish() }
                return
            }
            let wav = Self.wavData(samples: samples, sampleRate: sampleRate)
            DispatchQueue.main.async {
                guard token == self.generation else { return }
                do {
                    self.player = try AVAudioPlayer(data: wav)
                    self.player?.play()
                    let duration = self.player?.duration ?? 0
                    DispatchQueue.main.asyncAfter(deadline: .now() + duration + 0.1) {
                        if token == self.generation { onFinish() }
                    }
                } catch {
                    onFinish()
                }
            }
        }
        return true
    }

    func stop() {
        generation += 1
        player?.stop()
    }

    /// Pack float samples into 16-bit PCM WAV data.
    static func wavData(samples: [Float], sampleRate: Int) -> Data {
        var data = Data()
        let channels = 1
        let bitsPerSample = 16
        let byteRate = sampleRate * channels * bitsPerSample / 8
        let blockAlign = channels * bitsPerSample / 8
        let dataSize = samples.count * 2
        func appendString(_ s: String) { data.append(Data(s.utf8)) }
        func appendUInt32(_ v: UInt32) {
            var value = v.littleEndian
            data.append(Data(bytes: &value, count: 4))
        }
        func appendUInt16(_ v: UInt16) {
            var value = v.littleEndian
            data.append(Data(bytes: &value, count: 2))
        }
        appendString("RIFF")
        appendUInt32(UInt32(36 + dataSize))
        appendString("WAVE")
        appendString("fmt ")
        appendUInt32(16)
        appendUInt16(1) // PCM
        appendUInt16(UInt16(channels))
        appendUInt32(UInt32(sampleRate))
        appendUInt32(UInt32(byteRate))
        appendUInt16(UInt16(blockAlign))
        appendUInt16(UInt16(bitsPerSample))
        appendString("data")
        appendUInt32(UInt32(dataSize))
        for sample in samples {
            let clamped = max(-1, min(1, sample))
            var value = Int16(clamped * 32767).littleEndian
            data.append(Data(bytes: &value, count: 2))
        }
        return data
    }
}
