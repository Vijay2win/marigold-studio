import SwiftUI
import UIKit

/// Listen & Type: the app speaks a sentence, she types it from
/// hearing on the iPad keyboard. Typed words turn green in place
/// as they become correct. Compact layout that fits above the
/// keyboard: speaker buttons sit right beside the text box.
struct DictationView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var speech: SpeechService

    /// Starts mid-level (Confident) and climbs slowly: every 8
    /// finished sentences, one level up.
    @State private var level = 3
    @State private var finishedAtLevel = 0
    static let sentencesPerLevelUp = 8
    @State private var index = 0
    @State private var typed = ""
    @State private var finishedCount = 0
    @State private var praise: String? = nil
    @State private var praiseIndex = 0
    @State private var helpText: String? = nil
    @State private var showSentence = false
    @State private var completedCurrent = false
    @State private var focusRequest = 0
    /// Bumped on any manual navigation so a pending praise
    /// auto-advance cannot skip past what she chose.
    @State private var advanceToken = 0

    static let praises = [
        "WOW, Shanvi! Perfect listening and typing!",
        "You are AMAZING! Every word correct!",
        "Hooray! You typed the whole sentence!",
        "You can do ANYTHING! Superstar!",
        "Brilliant ears, brilliant fingers!",
        "Yay yay yay! Fantastic work!",
        "You are a sentence superstar!",
        "Incredible! Not one mistake!",
        "Bravo! Your typing is so fast and neat!",
        "Hip hip hooray! Great listening!",
        "You cracked the sentence like a detective!",
        "Magnificent! I am so proud of you!"
    ]

    private var sentence: String {
        DictationLibrary.sentence(level: level, index: index)
    }

    private var targetWords: [String] {
        sentence
            .trimmingCharacters(in: CharacterSet(charactersIn: "."))
            .replacingOccurrences(of: ",", with: "")
            .split(separator: " ")
            .map { $0.lowercased() }
    }

    private var typedWords: [String] {
        typed.lowercased()
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: ".", with: "")
            .split(separator: " ")
            .map(String.init)
    }

    private var isExact: Bool { typedWords == targetWords }

    /// Textbook paragraph box: starts roomy and grows with the
    /// text so every word stays visible, nothing hidden front
    /// or back, no scrolling inside the box.
    private var textBoxHeight: CGFloat {
        let charactersPerLine = 34
        let lines = max(3, Int(ceil(Double(max(typed.count, 1))
                                    / Double(charactersPerLine))))
        return min(320, CGFloat(44 + lines * 44))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Text("🎧 Listen & Type")
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .foregroundStyle(StudioTheme.dictationMagenta)
                Spacer()
                Text("⭐ \(finishedCount) · Level \(level) \(DictationLibrary.levelTitles[level - 1])\(level < 5 ? " · \(Self.sentencesPerLevelUp - finishedAtLevel) to level up" : " · Top level 👑")")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.inkSecondary)
            }

            levelPicker

            if showSentence {
                Text(sentence)
                    .font(.system(.title3, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.inkSecondary)
            }

            // Text box with speaker buttons right beside it, so
            // repeating is one tap without scrolling past the
            // keyboard. Typed words color in place.
            HStack(alignment: .top, spacing: 12) {
                ColoredTypingView(text: $typed,
                                  targetWords: targetWords,
                                  focusRequest: focusRequest)
                    .frame(height: textBoxHeight)
                    .background(RoundedRectangle(cornerRadius: 18)
                        .fill(StudioTheme.surfaceMuted))
                    .overlay(RoundedRectangle(cornerRadius: 18)
                        .strokeBorder(isExact ? StudioTheme.successGreen
                                      : StudioTheme.borderSoft,
                                      lineWidth: isExact ? 3 : 1.2))
                    .onChange(of: typed) { _, _ in
                        if isExact && !completedCurrent {
                            finishSentence()
                        }
                    }

                VStack(spacing: 12) {
                    Button {
                        speech.speak(sentence)
                    } label: {
                        Image(systemName: "speaker.wave.2.fill")
                            .font(.system(size: 30, weight: .bold))
                            .frame(width: 72, height: 56)
                    }
                    .buttonStyle(StudioPillButtonStyle(background: StudioTheme.dictationMagenta))
                    .accessibilityLabel("Hear the sentence again")

                    Button {
                        speech.speak(sentence, slower: true)
                    } label: {
                        Image(systemName: "tortoise.fill")
                            .font(.system(size: 26, weight: .bold))
                            .frame(width: 72, height: 52)
                    }
                    .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.hintGold))
                    .accessibilityLabel("Hear it slowly")
                }
            }

            if let helpText {
                HStack(alignment: .top, spacing: 10) {
                    Text("💡")
                    Text(helpText)
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(StudioTheme.inkPrimary)
                    Spacer()
                    SpeakButton(text: helpText, tint: StudioTheme.hintGold,
                                label: "")
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 16)
                    .fill(StudioTheme.hintGoldSoft))
            }

            HStack(spacing: 12) {
                Button {
                    checkTyped()
                } label: {
                    Label("Check", systemImage: "checkmark.circle.fill")
                }
                .buttonStyle(StudioPillButtonStyle(background: StudioTheme.successGreen))
                Button {
                    showSentence.toggle()
                } label: {
                    Label(showSentence ? "Hide" : "Peek",
                          systemImage: showSentence ? "eye.slash" : "eye")
                }
                .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.bookBlue))
                Button {
                    advanceToken += 1
                    praise = nil
                    nextSentence()
                } label: {
                    Label("Next Sentence", systemImage: "arrow.right.circle.fill")
                }
                .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.artCoral))
                Spacer()
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: 1100)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .studioPage()
        .navigationTitle("Listen & Type")
        .navigationBarTitleDisplayMode(.inline)
        .studioHomeButton()
        .onAppear {
            speech.speak(sentence)
            focusRequest += 1
        }
        .onDisappear {
            advanceToken += 1
            praise = nil
        }
        .overlay(alignment: .top) {
            if let praise {
                Text(praise)
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 26)
                    .padding(.vertical, 14)
                    .background(Capsule().fill(
                        LinearGradient(colors: [StudioTheme.dictationMagenta,
                                                StudioTheme.artCoral],
                                       startPoint: .leading,
                                       endPoint: .trailing)))
                    .shadow(radius: 12, y: 5)
                    .padding(.top, 56)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.6), value: praise)
    }

    private var levelPicker: some View {
        HStack(spacing: 10) {
            ForEach(1...5, id: \.self) { item in
                ChoiceChip(text: "\(item) \(DictationLibrary.levelTitles[item - 1])",
                           accent: StudioTheme.dictationMagenta,
                           isSelected: level == item) {
                    advanceToken += 1
                    praise = nil
                    level = item
                    finishedAtLevel = 0
                    index = 0
                    resetSentence()
                    speech.speak(sentence)
                }
            }
            Spacer()
        }
    }

    private func checkTyped() {
        if isExact {
            if !completedCurrent { finishSentence() }
            return
        }
        for i in targetWords.indices {
            let target = targetWords[i]
            if i >= typedWords.count {
                helpText = "You need \(targetWords.count - typedWords.count) more word(s). Tap the speaker to listen again!"
                speech.speak("Almost! Listen again for the last words.")
                return
            }
            let typedWord = typedWords[i]
            if typedWord == target { continue }
            if TypoChecker.isClose(typedWord, to: target) {
                let help = TypoChecker.help(typed: typedWord, target: target)
                helpText = "Word \(i + 1): you typed “\(typedWord)”. \(help)"
                speech.speak("So close! " + help)
            } else {
                helpText = "Word \(i + 1) is different. Split the right word and sound it out: \(WordSplitter.splitDisplay(target)). Tap the tortoise to hear it slowly."
                speech.speak("Good try! Listen to word \(i + 1) again, slowly.")
            }
            return
        }
    }

    private func finishSentence() {
        completedCurrent = true
        finishedCount += 1
        finishedAtLevel += 1
        appState.addStars(2)
        let message = Self.praises[praiseIndex % Self.praises.count]
        praiseIndex += 1
        praise = "🎉 " + message
        helpText = nil
        speech.speak(message + " The sentence was: " + sentence)
        let levelingUp = finishedAtLevel >= Self.sentencesPerLevelUp && level < 5
        let token = advanceToken
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(3))
            guard token == advanceToken else { return }
            praise = nil
            if levelingUp {
                level += 1
                finishedAtLevel = 0
                index = 0
                speech.speak("LEVEL UP! You are now level \(level), \(DictationLibrary.levelTitles[level - 1])! The sentences get a little trickier. You can do it, Shanvi!")
                praise = "🚀 LEVEL UP! Level \(level): \(DictationLibrary.levelTitles[level - 1])!"
                try? await Task.sleep(for: .seconds(2.5))
                guard token == advanceToken else { return }
                praise = nil
            }
            nextSentence()
        }
    }

    private func nextSentence() {
        index += 1
        resetSentence()
        speech.speak(sentence)
    }

    private func resetSentence() {
        typed = ""
        helpText = nil
        showSentence = false
        completedCurrent = false
        focusRequest += 1
    }
}

/// Text view that colors each typed word in place: green when the
/// word matches the sentence, gold when close, pink when different,
/// dark while still being typed. No separate feedback line.
struct ColoredTypingView: UIViewRepresentable {
    @Binding var text: String
    var targetWords: [String]
    var focusRequest: Int

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> UITextView {
        let view = UITextView()
        view.delegate = context.coordinator
        view.font = UIFont.rounded(ofSize: 32, weight: .semibold)
        view.backgroundColor = .clear
        view.autocorrectionType = .no
        view.autocapitalizationType = .sentences
        view.keyboardType = .default
        view.isScrollEnabled = false
        view.textContainerInset = UIEdgeInsets(top: 14, left: 14,
                                               bottom: 14, right: 14)
        view.accessibilityLabel = "Type the sentence you hear"
        return view
    }

    func updateUIView(_ view: UITextView, context: Context) {
        context.coordinator.parent = self
        if view.text != text {
            let selection = view.selectedRange
            view.attributedText = colored(text)
            view.selectedRange = selection
        } else {
            let selection = view.selectedRange
            view.attributedText = colored(text)
            view.selectedRange = selection
        }
        if context.coordinator.lastFocusRequest != focusRequest {
            context.coordinator.lastFocusRequest = focusRequest
            DispatchQueue.main.async { view.becomeFirstResponder() }
        }
    }

    private func colored(_ value: String) -> NSAttributedString {
        let result = NSMutableAttributedString(string: value)
        let baseFont = UIFont.rounded(ofSize: 32, weight: .semibold)
        result.addAttribute(.font, value: baseFont,
                            range: NSRange(location: 0, length: result.length))
        result.addAttribute(.foregroundColor,
                            value: UIColor.label,
                            range: NSRange(location: 0, length: result.length))
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = 8
        result.addAttribute(.paragraphStyle, value: paragraph,
                            range: NSRange(location: 0, length: result.length))
        // Color each completed word (followed by a space, or the
        // whole text when it exactly matches so far).
        let words = value.split(separator: " ", omittingEmptySubsequences: false)
        var location = 0
        for (i, rawWord) in words.enumerated() {
            let word = String(rawWord)
            let length = (word as NSString).length
            defer { location += length + 1 }
            guard !word.isEmpty, i < targetWords.count else { continue }
            let cleaned = word.lowercased()
                .trimmingCharacters(in: CharacterSet(charactersIn: ".,"))
            let isLast = i == words.count - 1
            let color: UIColor
            if cleaned == targetWords[i] {
                color = UIColor.systemGreen
            } else if isLast && !value.hasSuffix(" ") {
                color = UIColor.label // still typing this word
            } else if TypoChecker.isClose(cleaned, to: targetWords[i]) {
                color = UIColor.systemOrange
            } else {
                color = UIColor.systemPink
            }
            result.addAttribute(.foregroundColor, value: color,
                                range: NSRange(location: location, length: length))
        }
        return result
    }

    final class Coordinator: NSObject, UITextViewDelegate {
        var parent: ColoredTypingView
        var lastFocusRequest = -1
        init(_ parent: ColoredTypingView) { self.parent = parent }
        func textViewDidChange(_ textView: UITextView) {
            parent.text = textView.text
        }
    }
}

extension UIFont {
    static func rounded(ofSize size: CGFloat, weight: UIFont.Weight) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: weight)
        if let descriptor = base.fontDescriptor.withDesign(.rounded) {
            return UIFont(descriptor: descriptor, size: size)
        }
        return base
    }
}
