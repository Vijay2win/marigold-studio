import AVFoundation
import Foundation

/// Packaged Kokoro neural voice (Apache-2.0), run on-device by
/// sherpa-onnx. Model files live in the app bundle under Kokoro/
/// (fetched by scripts/fetch-voice.sh, not stored in git).
/// If anything is missing or fails, SpeechService falls back to
/// the Apple voice, so speech never breaks.
///
/// The lexicon frontend silently skips anything it has no entry
/// for, and it has no entries for digits or symbols. Every string
/// therefore goes through `normalizedForSpeech` first, which
/// spells numbers out, turns symbols into words, drops emoji, and
/// respells the handful of app words missing from the lexicon.
final class KokoroSpeechEngine {
    private var tts: SherpaOnnxOfflineTtsWrapper?
    private var player: AVAudioPlayer?
    private let queue = DispatchQueue(label: "kokoro.tts", qos: .userInitiated)
    private let lock = NSLock()
    private var generation = 0
    /// Generated audio by normalized text + speed. Praise lines,
    /// instructions, and repeated words replay instantly.
    private var cache: [String: Data] = [:]
    private var cacheOrder: [String] = []
    /// Signaled when the current chunk finishes playing, or
    /// early when speech is interrupted, so an interrupted chunk
    /// never blocks the next utterance for its full duration.
    private var playbackWait: DispatchSemaphore?

    /// Load the model in the background at app start so the first
    /// tap does not pay the multi-second model load.
    func preload() {
        queue.async { [weak self] in _ = self?.loadIfNeeded() }
    }

    // MARK: - Disk cache (survives relaunch)

    private static var cacheDirectory: URL? {
        let dir = FileManager.default.urls(for: .cachesDirectory,
                                           in: .userDomainMask).first?
            .appendingPathComponent("KokoroCache", isDirectory: true)
        if let dir {
            try? FileManager.default.createDirectory(
                at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    private static func diskCacheURL(for key: String) -> URL? {
        var hash: UInt64 = 1469598103934665603
        for byte in key.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 1099511628211
        }
        return cacheDirectory?.appendingPathComponent("\(hash).wav")
    }

    /// Warm female reader (af_heart in Kokoro en-v0_19 voice list).
    static let speakerId = 3

    var isAvailable: Bool { Self.modelPaths() != nil }

    /// Human-readable load status for Settings diagnostics.
    private(set) var status = "not tried yet"

    private func nextGeneration() -> Int {
        lock.lock(); defer { lock.unlock() }
        generation += 1
        return generation
    }

    private func isCurrent(_ token: Int) -> Bool {
        lock.lock(); defer { lock.unlock() }
        return token == generation
    }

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
        guard let paths = Self.modelPaths() else {
            status = "model files not found in bundle"
            NSLog("Kokoro: %@", status)
            return nil
        }
        NSLog("Kokoro: loading model %@", paths.model)
        let dataDir = Bundle.main.path(forResource: "espeak-ng-data",
                                       ofType: nil, inDirectory: "Kokoro") ?? ""
        let kokoro = sherpaOnnxOfflineTtsKokoroModelConfig(
            model: paths.model,
            voices: paths.voices,
            tokens: paths.tokens,
            dataDir: dataDir,
            lexicon: paths.lexicon)
        // CPU only: the CoreML provider crashes inside ORT on
        // this model (uncaught Ort::Exception), so it cannot be
        // tried with a fallback.
        for provider in ["cpu"] {
            let modelConfig = sherpaOnnxOfflineTtsModelConfig(
                kokoro: kokoro,
                numThreads: 2,
                debug: 0, provider: provider)
            var config = sherpaOnnxOfflineTtsConfig(model: modelConfig)
            let engine = SherpaOnnxOfflineTtsWrapper(config: &config)
            if engine.tts != nil {
                status = "loaded (\(provider))"
                NSLog("Kokoro: loaded with provider %@", provider)
                tts = engine
                return engine
            }
            NSLog("Kokoro: provider %@ failed, trying next", provider)
        }
        status = "engine failed to load model"
        NSLog("Kokoro: %@", status)
        return nil

    }

    /// Speak with Kokoro. Returns false when the model is not
    /// packaged, so the caller can use the Apple voice instead.
    /// `onFinish` reports false when generation failed, so the
    /// caller can still fall back instead of staying silent.
    @discardableResult
    func speak(_ text: String, slower: Bool,
               onFinish: @escaping (Bool) -> Void) -> Bool {
        guard isAvailable else { return false }
        let token = nextGeneration()
        player?.stop()
        signalPlaybackWait()
        let spoken = Self.normalizedForSpeech(text)
        queue.async { [weak self] in
            guard let self else { return }
            // Superseded while queued behind an earlier sentence:
            // skip the synthesis entirely so the newest request
            // is not stuck waiting for speech nobody will hear.
            guard self.isCurrent(token) else { return }
            // Split into sentence chunks and pipeline: chunk 1
            // starts playing while later chunks are still being
            // generated, so long text starts speaking quickly.
            let chunks = Self.speechChunks(spoken)
            guard let engine = self.loadIfNeeded() else {
                DispatchQueue.main.async {
                    if self.isCurrent(token) { onFinish(false) }
                }
                return
            }
            var anyPlayed = false
            // Playback of the previous chunk, still in flight
            // while the next chunk generates below.
            var pendingPlayback: DispatchSemaphore?
            for chunk in chunks {
                guard self.isCurrent(token) else { return }
                let cacheKey = chunk + (slower ? "|slow" : "|normal")
                var wav = self.cache[cacheKey]
                if wav == nil, let url = Self.diskCacheURL(for: cacheKey),
                   let data = try? Data(contentsOf: url) {
                    wav = data
                    self.cache[cacheKey] = data
                }
                if wav == nil {
                    var genConfig = SherpaOnnxGenerationConfigSwift()
                    genConfig.sid = Self.speakerId
                    genConfig.speed = slower ? 0.95 : 1.15
                    genConfig.silenceScale = 0.2
                    let started = Date()
                    let audio = engine.generateWithConfig(
                        text: chunk, config: genConfig, callback: nil, arg: nil)
                    NSLog("Kokoro: generated %d chars in %.2fs",
                          chunk.count, Date().timeIntervalSince(started))
                    let samples = audio.samples
                    let sampleRate = Int(audio.sampleRate)
                    guard audio.audio != nil, !samples.isEmpty, sampleRate > 0 else {
                        continue
                    }
                    let generated = Self.wavData(samples: samples,
                                                 sampleRate: sampleRate)
                    self.cache[cacheKey] = generated
                    if let url = Self.diskCacheURL(for: cacheKey) {
                        try? generated.write(to: url)
                    }
                    self.cacheOrder.append(cacheKey)
                    if self.cacheOrder.count > 200 {
                        let evict = self.cacheOrder.removeFirst()
                        self.cache[evict] = nil
                    }
                    wav = generated
                }
                guard let data = wav else { continue }
                anyPlayed = true
                // This chunk was generated while the previous one
                // was playing; only now wait for that playback to
                // end, then start this chunk and loop around to
                // generate the next one during its playback.
                if let pendingPlayback {
                    self.waitForPlayback(pendingPlayback)
                }
                guard self.isCurrent(token) else { return }
                pendingPlayback = self.startPlayback(data, token: token)
            }
            if let pendingPlayback {
                self.waitForPlayback(pendingPlayback)
            }
            if anyPlayed {
                DispatchQueue.main.async {
                    if self.isCurrent(token) { onFinish(true) }
                }
            } else {
                self.status = "generation returned no audio"
                NSLog("Kokoro: %@", self.status)
                DispatchQueue.main.async {
                    if self.isCurrent(token) { onFinish(false) }
                }
            }
        }
        return true
    }

    /// Split normalized text into sentence-sized chunks.
    static func speechChunks(_ text: String) -> [String] {
        var chunks: [String] = []
        var current = ""
        for part in text.split(separator: " ") {
            current += (current.isEmpty ? "" : " ") + part
            if part.hasSuffix(".") || part.hasSuffix("!") || part.hasSuffix("?") {
                chunks.append(current)
                current = ""
            }
        }
        if !current.isEmpty { chunks.append(current) }
        return chunks.isEmpty ? [text] : chunks
    }

    /// Start playing a chunk and return immediately, with a
    /// semaphore signaled when playback ends (or is interrupted).
    /// The caller generates the next chunk while this one plays,
    /// then waits on the semaphore before starting the next.
    private func startPlayback(_ wav: Data,
                               token: Int) -> DispatchSemaphore? {
        let done = DispatchSemaphore(value: 0)
        // Publish the wait before playback starts so an
        // interrupt landing mid-start still wakes it.
        lock.lock()
        playbackWait = done
        lock.unlock()
        var started = false
        // Synchronous so the player exists before generation of
        // the next chunk begins; this runs on the generation
        // queue, never the main thread.
        DispatchQueue.main.sync { [weak self] in
            guard let self, self.isCurrent(token) else { return }
            do {
                self.player = try AVAudioPlayer(data: wav)
                self.player?.play()
                let duration = self.player?.duration ?? 0
                started = true
                DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
                    done.signal()
                }
            } catch {
                started = false
            }
        }
        guard started else {
            lock.lock()
            if playbackWait === done { playbackWait = nil }
            lock.unlock()
            return nil
        }
        return done
    }

    private func waitForPlayback(_ done: DispatchSemaphore) {
        _ = done.wait(timeout: .now() + 120)
        lock.lock()
        if playbackWait === done { playbackWait = nil }
        lock.unlock()
    }

    /// Wake a chunk wait early when speech is interrupted, so
    /// the newest utterance is not queued behind the full
    /// remaining duration of speech nobody will hear.
    private func signalPlaybackWait() {
        lock.lock()
        let done = playbackWait
        lock.unlock()
        done?.signal()
    }

    func stop() {
        _ = nextGeneration()
        player?.stop()
        signalPlaybackWait()
    }

    // MARK: - Text normalization for the lexicon frontend

    /// App words with no lexicon entry, respelled with words that
    /// do have entries so they are spoken instead of skipped.
    static let respellings: [(String, String)] = [
        ("shanvi", "Shan vee"),
        ("hippity", "hip"),
        ("treehouse", "tree house"),
        ("seahorse", "sea horse"),
        ("pufferfish", "puffer fish"),
        ("sandcastle", "sand castle"),
        ("icecream", "ice cream"),
        ("toadstool", "toad stool"),
        ("smoothie", "smooth ee"),
        ("sauropod", "sore oh pod"),
        ("sauropods", "sore oh pods"),
        ("clickety", "click et ee"),
        ("priya", "Pree ya"),
        ("ella", "Ell uh"),
    ]

    static func normalizedForSpeech(_ text: String) -> String {
        var result = text.replacingOccurrences(of: "\u{2019}", with: "'")

        for (word, spoken) in respellings {
            result = replace(pattern: "\\b\(word)\\b", in: result) { _ in spoken }
        }
        // Money: $5, $5.50, $5.5
        result = replace(pattern: "\\$(\\d+)(?:\\.(\\d{1,2}))?", in: result) { groups in
            let dollars = Int(groups[1]) ?? 0
            var spoken = numberWords(dollars) + (dollars == 1 ? " dollar" : " dollars")
            let centsText = groups[2]
            if !centsText.isEmpty {
                let cents = (Int(centsText) ?? 0) * (centsText.count == 1 ? 10 : 1)
                if cents > 0 {
                    spoken += " and " + numberWords(cents)
                        + (cents == 1 ? " cent" : " cents")
                }
            }
            return spoken
        }
        // Cents: 50¢
        result = replace(pattern: "(\\d+)\\s*¢", in: result) { groups in
            let cents = Int(groups[1]) ?? 0
            return numberWords(cents) + (cents == 1 ? " cent" : " cents")
        }
        // Percent: 15%
        result = replace(pattern: "(\\d+(?:\\.\\d+)?)\\s*%", in: result) { groups in
            decimalWords(groups[1]) + " percent"
        }
        // Clock time: 7:05, 7:30, 7:00
        result = replace(pattern: "\\b(\\d{1,2}):(\\d{2})\\b", in: result) { groups in
            let hour = numberWords(Int(groups[1]) ?? 0)
            let minute = Int(groups[2]) ?? 0
            if minute == 0 { return hour + " o'clock" }
            if minute < 10 { return hour + " oh " + numberWords(minute) }
            return hour + " " + numberWords(minute)
        }
        // Fractions: 3/4
        result = replace(pattern: "\\b(\\d+)\\s*/\\s*(\\d+)\\b", in: result) { groups in
            numberWords(Int(groups[1]) ?? 0) + " over "
                + numberWords(Int(groups[2]) ?? 0)
        }
        // Decimals: 5.50
        result = replace(pattern: "\\b\\d+\\.\\d+\\b", in: result) { groups in
            decimalWords(groups[0])
        }
        // Ordinals: 1st, 2nd, 3rd, 4th
        result = replace(pattern: "\\b(\\d+)(?:st|nd|rd|th)\\b", in: result) { groups in
            ordinalWords(Int(groups[1]) ?? 0)
        }
        // Plain integers, with optional thousands commas. A
        // leading zero (clock minutes like 05) is spoken digit by
        // digit, and a trailing s (count by 5s) stays attached.
        result = replace(pattern: "\\d[\\d,]*", in: result) { groups in
            let digits = groups[0].replacingOccurrences(of: ",", with: "")
            if digits.count > 1, digits.hasPrefix("0") {
                return digits.map {
                    $0 == "0" ? "oh" : numberWords(Int(String($0)) ?? 0)
                }.joined(separator: " ")
            }
            return numberWords(Int(digits) ?? 0)
        }
        // Symbols that survive in hints and praise lines.
        let symbols: [(String, String)] = [
            ("+", " plus "), ("=", " equals "), ("×", " times "),
            ("÷", " divided by "), ("−", " minus "), ("&", " and "),
            ("¢", " cents "), ("$", " dollars "), ("%", " percent "),
            ("*", " star "), ("#", " number "), ("@", " at "),
        ]
        for (symbol, spoken) in symbols {
            result = result.replacingOccurrences(of: symbol, with: spoken)
        }
        // Drop emoji and anything else the lexicon cannot say,
        // keeping letters, basic punctuation, and apostrophes.
        let kept = result.unicodeScalars.filter { scalar in
            scalar.isASCII && (CharacterSet.alphanumerics
                .union(CharacterSet(charactersIn: " .,!?:;()'-\n"))
                .contains(scalar))
        }
        result = String(String.UnicodeScalarView(kept))
        return result
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    /// Regex replace where the closure receives the full match at
    /// index 0 and capture groups after it (missing groups as "").
    private static func replace(pattern: String, in text: String,
                                with transform: ([String]) -> String) -> String {
        guard let regex = try? NSRegularExpression(
            pattern: pattern, options: [.caseInsensitive]) else { return text }
        var result = text
        let matches = regex.matches(
            in: text, range: NSRange(text.startIndex..., in: text))
        for match in matches.reversed() {
            var groups: [String] = []
            for index in 0..<match.numberOfRanges {
                let range = match.range(at: index)
                groups.append(range.location == NSNotFound
                    ? "" : (text as NSString).substring(with: range))
            }
            if let range = Range(match.range, in: result) {
                result.replaceSubrange(range, with: transform(groups))
            }
        }
        return result
    }

    static func decimalWords(_ text: String) -> String {
        let parts = text.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 2 else {
            return numberWords(Int(text) ?? 0)
        }
        let digits = parts[1].map { numberWords(Int(String($0)) ?? 0) }
        return numberWords(Int(parts[0]) ?? 0) + " point "
            + digits.joined(separator: " ")
    }

    static func numberWords(_ value: Int) -> String {
        if value < 0 { return "minus " + numberWords(-value) }
        let ones = ["zero", "one", "two", "three", "four", "five", "six",
                    "seven", "eight", "nine", "ten", "eleven", "twelve",
                    "thirteen", "fourteen", "fifteen", "sixteen",
                    "seventeen", "eighteen", "nineteen"]
        let tens = ["", "", "twenty", "thirty", "forty", "fifty",
                    "sixty", "seventy", "eighty", "ninety"]
        if value < 20 { return ones[value] }
        if value < 100 {
            let rest = value % 10
            return tens[value / 10] + (rest > 0 ? " " + ones[rest] : "")
        }
        if value < 1000 {
            let rest = value % 100
            return ones[value / 100] + " hundred"
                + (rest > 0 ? " " + numberWords(rest) : "")
        }
        if value < 1_000_000 {
            let rest = value % 1000
            return numberWords(value / 1000) + " thousand"
                + (rest > 0 ? " " + numberWords(rest) : "")
        }
        let rest = value % 1_000_000
        return numberWords(value / 1_000_000) + " million"
            + (rest > 0 ? " " + numberWords(rest) : "")
    }

    static func ordinalWords(_ value: Int) -> String {
        let irregular: [String: String] = [
            "one": "first", "two": "second", "three": "third",
            "five": "fifth", "eight": "eighth", "nine": "ninth",
            "twelve": "twelfth",
        ]
        var words = numberWords(value).split(separator: " ").map(String.init)
        guard var last = words.popLast() else { return numberWords(value) }
        if let word = irregular[last] {
            return (words + [word]).joined(separator: " ")
        }
        if last.hasSuffix("y") {
            last = String(last.dropLast()) + "ieth"
        } else {
            last += "th"
        }
        return (words + [last]).joined(separator: " ")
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
