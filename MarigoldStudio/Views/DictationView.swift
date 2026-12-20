import SwiftUI

/// Listen & Type: the app speaks a sentence, she types it from
/// hearing. Word-by-word feedback, typo help with word splitting,
/// big spoken congratulations, then the next sentence. Thousands of
/// sentences across five complexity levels.
struct DictationView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var speech: SpeechService

    /// Starts mid-level (Confident) and climbs automatically as
    /// she finishes sentences: every 3 finished, one level up.
    @State private var level = 3
    @State private var finishedAtLevel = 0
    static let sentencesPerLevelUp = 3
    @State private var index = 0
    @State private var typed = ""
    @State private var finishedCount = 0
    @State private var praise: String? = nil
    @State private var praiseIndex = 0
    @State private var helpText: String? = nil
    @State private var showSentence = false
    @State private var completedCurrent = false
    @FocusState private var fieldFocused: Bool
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

    var body: some View {
        ScrollView {
        VStack(alignment: .leading, spacing: 20) {
            RoomHeader(emoji: "🎧", title: "Listen & Type",
                       subtitle: "I say a sentence, you type it on the keyboard",
                       accent: StudioTheme.dictationMagenta)
            levelPicker
            VStack(spacing: 20) {
                Text("🎧 Listen, then type the sentence!")
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .foregroundStyle(StudioTheme.dictationMagenta)

                HStack(spacing: 12) {
                    Button {
                        speech.speak(sentence)
                    } label: {
                        Label("Hear the Sentence", systemImage: "speaker.wave.2.fill")
                    }
                    .buttonStyle(StudioPillButtonStyle(background: StudioTheme.dictationMagenta))
                    Button {
                        speech.speak(sentence, slower: true)
                    } label: {
                        Label("Slowly", systemImage: "tortoise.fill")
                    }
                    .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.hintGold))
                    Button {
                        showSentence.toggle()
                    } label: {
                        Label(showSentence ? "Hide Words" : "Peek",
                              systemImage: showSentence ? "eye.slash" : "eye")
                    }
                    .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.bookBlue))
                }

                if showSentence {
                    Text(sentence)
                        .font(.system(.title3, design: .rounded).weight(.semibold))
                        .foregroundStyle(StudioTheme.inkSecondary)
                        .multilineTextAlignment(.center)
                }

                wordFeedback

                TextField("Tap here and type what you hear…", text: $typed)
                    .font(.system(size: 30, weight: .semibold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .autocorrectionDisabled(true)
                    .textInputAutocapitalization(.sentences)
                    .focused($fieldFocused)
                    .keyboardType(.default)
                    .submitLabel(.done)
                    .padding(18)
                    .frame(maxWidth: 760)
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
                    .onSubmit { checkTyped() }

                if let helpText {
                    HStack(alignment: .top, spacing: 10) {
                        Text("💡")
                        Text(helpText)
                            .font(.system(.title3, design: .rounded))
                            .foregroundStyle(StudioTheme.inkPrimary)
                        Spacer()
                        SpeakButton(text: helpText, tint: StudioTheme.hintGold,
                                    label: "")
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 18)
                        .fill(StudioTheme.hintGoldSoft))
                }

                HStack(spacing: 12) {
                    Button {
                        checkTyped()
                    } label: {
                        Label("Check My Sentence", systemImage: "checkmark.circle.fill")
                    }
                    .buttonStyle(StudioPillButtonStyle(background: StudioTheme.successGreen))
                    Button {
                        advanceToken += 1
                        praise = nil
                        nextSentence()
                    } label: {
                        Label("Next Sentence", systemImage: "arrow.right.circle.fill")
                    }
                    .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.artCoral))
                }

                Text("Finished: \(finishedCount) ⭐   Level \(level) \(DictationLibrary.levelTitles[level - 1])   \(level < 5 ? "· \(Self.sentencesPerLevelUp - finishedAtLevel) more to level up! 🚀" : "· Top level! 👑")")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.inkSecondary)
            }
            .padding(20)
            .frame(maxWidth: .infinity)
            .studioCard(accent: StudioTheme.dictationMagenta)
        }
        .onAppear {
            speech.speak(sentence)
            // Bring up the iPad keyboard right away so she can type.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                fieldFocused = true
            }
        }
        .onTapGesture { fieldFocused = true }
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
        .padding(16)
        .frame(maxWidth: 1100)
        .frame(maxWidth: .infinity)
        }
        .studioPage()
        .navigationTitle("Listen & Type")
        .navigationBarTitleDisplayMode(.inline)
        .studioHomeButton()
        .onDisappear {
            // Leaving the room cancels any pending praise advance.
            advanceToken += 1
            praise = nil
        }
    }

    private var levelPicker: some View {
        HStack(spacing: 12) {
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

    /// One chip per target word: green correct, gold close (typo),
    /// pink different, gray not typed yet. Shows the word split for
    /// close words so she can fix them herself.
    private var wordFeedback: some View {
        FlowChips(words: targetWords.indices.map { i in
            wordChipLabel(i)
        }, accent: StudioTheme.dictationMagenta) { _ in }
    }

    private func wordChipLabel(_ i: Int) -> String {
        let target = targetWords[i]
        guard i < typedWords.count else { return "_____ " }
        let typedWord = typedWords[i]
        if typedWord == target { return "✅ \(typedWord)" }
        if TypoChecker.isClose(typedWord, to: target) {
            return "🔍 \(typedWord) (close!)"
        }
        return "❌ \(typedWord)"
    }

    private func checkTyped() {
        if isExact {
            if !completedCurrent { finishSentence() }
            return
        }
        // Find the first problem word and teach the fix.
        for i in targetWords.indices {
            let target = targetWords[i]
            if i >= typedWords.count {
                helpText = "You need \(targetWords.count - typedWords.count) more word(s). Listen again, slowly!"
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
                helpText = "Word \(i + 1) is different. Split the right word and sound it out: \(WordSplitter.splitDisplay(target)). Tap Slowly to hear it again."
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
                speech.speak("LEVEL UP! You are now level \(level), \(DictationLibrary.levelTitles[level - 1])! The sentences get trickier. You can do it, Shanvi!")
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
        fieldFocused = true
    }
}
