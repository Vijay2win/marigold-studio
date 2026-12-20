import SwiftUI

struct WordStudioView: View {
    enum Mode: String, CaseIterable, Identifiable {
        case sentences = "Build a Sentence"
        case typing = "Type the Word"
        case writing = "My Writing"
        var id: String { rawValue }
        var emoji: String {
            switch self {
            case .sentences: return "💬"
            case .typing: return "⌨️"
            case .writing: return "✏️"
            }
        }
    }

    @State private var mode: Mode = .sentences

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                RoomHeader(emoji: "💬", title: "Words",
                           subtitle: "Build sentences",
                           accent: StudioTheme.wordLavender)

                HStack(spacing: 12) {
                    ForEach(Mode.allCases) { item in
                        ChoiceChip(text: item.rawValue, emoji: item.emoji,
                                   accent: StudioTheme.wordLavender,
                                   isSelected: mode == item) {
                            mode = item
                        }
                    }
                    Spacer()
                }

                switch mode {
                case .sentences:
                    SentenceBuilderView()
                case .typing:
                    TypingPracticeView()
                case .writing:
                    FreeWritingView()
                }
            }
            .padding(16)
            .frame(maxWidth: 1100)
            .frame(maxWidth: .infinity)
        }
        .studioPage()
        .navigationTitle("Words")
        .navigationBarTitleDisplayMode(.inline)
        .studioHomeButton()
    }
}

// MARK: - Sentence builder: pick one part from each row

struct SentenceBuilderView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var speech: SpeechService

    @State private var sceneIndex: Int = 0
    @State private var picks: [String: String] = [:]   // slot id -> chosen option
    @State private var celebration: String? = nil

    private var scene: SentenceScene {
        WordStudioLibrary.scenes[sceneIndex % WordStudioLibrary.scenes.count]
    }

    private var builtSentence: String {
        scene.slots.compactMap { picks[$0.id] }.joined(separator: " ")
    }

    private var isComplete: Bool {
        scene.slots.allSatisfy { picks[$0.id] != nil }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            scenePicker
            questionCard
            ForEach(scene.slots) { slot in
                slotRow(slot)
            }
            sentenceCard
        }
        .onAppear { loadSamplePicks() }
        .overlay {
            if let celebration {
                CelebrationOverlay(title: "Lovely sentence! 💬",
                                   message: celebration,
                                   starsEarned: 2) {
                    self.celebration = nil
                }
            }
        }
    }

    private var scenePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(Array(WordStudioLibrary.scenes.enumerated()), id: \.element.id) { index, item in
                    ChoiceChip(text: item.title, emoji: item.emoji,
                               accent: StudioTheme.wordLavender,
                               isSelected: index == sceneIndex) {
                        sceneIndex = index
                        loadSamplePicks()
                    }
                }
            }
            .padding(.vertical, 2)
        }
    }

    private var questionCard: some View {
        HStack(spacing: 16) {
            Text(scene.emoji).font(.system(size: 44))
            VStack(alignment: .leading, spacing: 4) {
                Text(scene.promptQuestion)
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .foregroundStyle(StudioTheme.inkPrimary)
                Text("Tap one choice in each row to build your answer.")
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(StudioTheme.inkSecondary)
            }
            Spacer()
            SpeakButton(text: scene.promptQuestion)
        }
        .padding(20)
        .studioCard(accent: StudioTheme.wordLavender, background: StudioTheme.wordLavenderSoft)
    }

    private func slotRow(_ slot: SentenceSlot) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(slot.label)
                .font(.system(.headline, design: .rounded).weight(.bold))
                .foregroundStyle(Color(hex: slot.accentHex))
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 230), spacing: 12)], spacing: 12) {
                ForEach(slot.options, id: \.self) { option in
                    ChoiceChip(text: option,
                               accent: Color(hex: slot.accentHex),
                               isSelected: picks[slot.id] == option) {
                        picks[slot.id] = option
                        speech.speak(option.replacingOccurrences(of: ".", with: ""))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .padding(18)
        .studioCard(accent: Color(hex: slot.accentHex))
    }

    private var sentenceCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Your sentence:")
                .font(.system(.headline, design: .rounded).weight(.bold))
                .foregroundStyle(StudioTheme.inkSecondary)
            Text(isComplete ? builtSentence : "Pick one choice in every row…")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(isComplete ? StudioTheme.inkPrimary : StudioTheme.inkSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 12) {
                Button {
                    speech.speak(builtSentence)
                } label: {
                    Label("Listen", systemImage: "speaker.wave.2.fill")
                }
                .buttonStyle(StudioPillButtonStyle(background: StudioTheme.wordLavender))
                .disabled(!isComplete)
                .opacity(isComplete ? 1 : 0.45)

                Button {
                    speech.speak(builtSentence, slower: true)
                } label: {
                    Label("Listen Slowly", systemImage: "tortoise.fill")
                }
                .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.wordLavender))
                .disabled(!isComplete)
                .opacity(isComplete ? 1 : 0.45)

                Button {
                    appState.addSentence(SavedSentence(
                        text: builtSentence, emoji: scene.emoji, sceneTitle: scene.title
                    ))
                    appState.addStars(2)
                    celebration = "“\(builtSentence)” is saved in your book. Try saying it out loud!"
                    speech.speak("Lovely sentence! \(builtSentence)")
                } label: {
                    Label("Save Sentence", systemImage: "heart.fill")
                }
                .buttonStyle(StudioPillButtonStyle(background: StudioTheme.successGreen))
                .disabled(!isComplete)
                .opacity(isComplete ? 1 : 0.45)

                Spacer()

                Button {
                    sceneIndex = (sceneIndex + 1) % WordStudioLibrary.scenes.count
                    loadSamplePicks()
                } label: {
                    Label("Next Scene", systemImage: "arrow.right.circle.fill")
                }
                .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.artCoral))
            }
            Text("Tip: listen first, then say the whole sentence out loud. You can repeat it as many times as you like. 💜")
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(StudioTheme.inkSecondary)
        }
        .padding(22)
        .studioCard(accent: StudioTheme.wordLavender, background: StudioTheme.wordLavenderSoft)
    }

    private func loadSamplePicks() {
        // Start from the sample sentence so she always sees a full,
        // correct sentence first, then can change any part.
        picks = [:]
        for slot in scene.slots {
            let contained = slot.options.filter { scene.sampleSentence.contains($0) }
            if let match = contained.max(by: { $0.count < $1.count }) {
                picks[slot.id] = match
            } else {
                picks[slot.id] = slot.options.first
            }
        }
    }
}

// MARK: - Typing practice: see it, hear it, type it

struct TypingPracticeView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var speech: SpeechService

    @State private var categoryIndex: Int = 0
    @State private var wordIndex: Int = 0
    @State private var typed: String = ""
    @State private var showSentenceHint = false
    @State private var showSpellingHelp = false
    @State private var finishedCount: Int = 0
    @State private var celebration: String? = nil
    @FocusState private var fieldFocused: Bool

    private var category: WordCategory {
        WordStudioLibrary.categories[categoryIndex % WordStudioLibrary.categories.count]
    }

    private var practiceWord: PracticeWord {
        category.words[wordIndex % category.words.count]
    }

    private var typedUpper: String { typed.uppercased() }
    private var isCorrect: Bool { typedUpper == practiceWord.word }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Array(WordStudioLibrary.categories.enumerated()), id: \.element.id) { index, item in
                        ChoiceChip(text: item.title, emoji: item.emoji,
                                   accent: Color(hex: item.accentHex),
                                   isSelected: index == categoryIndex) {
                            categoryIndex = index
                            wordIndex = 0
                            resetWord()
                        }
                    }
                }
                .padding(.vertical, 2)
            }

            VStack(spacing: 20) {
                Text(practiceWord.emoji)
                    .font(.system(size: 84))

                // Blank tiles: the word is NOT spelled out. She
                // hears it and types from memory. Letters appear
                // only when she asks for spelling help.
                HStack(spacing: 8) {
                    ForEach(Array(practiceWord.word.enumerated()), id: \.offset) { index, letter in
                        let typedLetter: Character? = index < typedUpper.count
                            ? Array(typedUpper)[index] : nil
                        Text(showSpellingHelp ? String(letter) : (typedLetter.map(String.init) ?? "·"))
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .foregroundStyle(tileForeground(typed: typedLetter, answer: letter))
                            .frame(width: 56, height: 68)
                            .background(RoundedRectangle(cornerRadius: 14)
                                .fill(tileBackground(typed: typedLetter, answer: letter)))
                            .overlay(RoundedRectangle(cornerRadius: 14)
                                .strokeBorder(StudioTheme.borderSoft, lineWidth: 1.2))
                    }
                }

                if showSpellingHelp {
                    VStack(spacing: 10) {
                        Text("Split it and sound it out:")
                            .font(.system(.headline, design: .rounded).weight(.semibold))
                            .foregroundStyle(StudioTheme.inkSecondary)
                        HStack(spacing: 10) {
                            ForEach(Array(WordSplitter.split(practiceWord.word).enumerated()),
                                    id: \.offset) { _, chunk in
                                Text(chunk.uppercased())
                                    .font(.system(size: 34, weight: .bold, design: .rounded))
                                    .foregroundStyle(StudioTheme.wordLavender)
                                    .padding(.horizontal, 18)
                                    .padding(.vertical, 10)
                                    .background(RoundedRectangle(cornerRadius: 16)
                                        .fill(StudioTheme.wordLavenderSoft))
                            }
                        }
                        Text(practiceWord.word.map(String.init).joined(separator: " - "))
                            .font(.system(.title3, design: .rounded).weight(.bold))
                            .foregroundStyle(StudioTheme.inkPrimary)
                    }
                }

                TextField("Type the word here", text: $typed)
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled(true)
                    .focused($fieldFocused)
                    .padding(18)
                    .frame(maxWidth: 560)
                    .background(RoundedRectangle(cornerRadius: 18).fill(StudioTheme.surfaceMuted))
                    .overlay(RoundedRectangle(cornerRadius: 18)
                        .strokeBorder(isCorrect ? StudioTheme.successGreen : StudioTheme.borderSoft,
                                      lineWidth: isCorrect ? 3 : 1.2))
                    .onChange(of: typed) { _, newValue in
                        let lettersOnly = newValue.uppercased().filter { $0.isLetter }
                        if lettersOnly != newValue { typed = lettersOnly }
                        if lettersOnly == practiceWord.word {
                            wordFinished()
                        }
                    }

                if showSentenceHint {
                    Text(practiceWord.sentence)
                        .font(.system(.title3, design: .rounded))
                        .foregroundStyle(StudioTheme.inkPrimary)
                        .multilineTextAlignment(.center)
                }

                HStack(spacing: 12) {
                    Button {
                        speech.speak(practiceWord.word.lowercased())
                    } label: {
                        Label("Hear the Word", systemImage: "speaker.wave.2.fill")
                    }
                    .buttonStyle(StudioPillButtonStyle(background: StudioTheme.wordLavender))

                    Button {
                        showSpellingHelp = true
                        let chunks = WordSplitter.split(practiceWord.word)
                        speech.speak("Let's split it. " + chunks.joined(separator: ", ")
                                     + ". " + practiceWord.word.map(String.init).joined(separator: ", ")
                                     + ". " + practiceWord.word.lowercased() + "!")
                    } label: {
                        Label("Help Me Spell", systemImage: "textformat.abc")
                    }
                    .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.bookBlue))

                    Button {
                        showSentenceHint.toggle()
                        if showSentenceHint { speech.speak(practiceWord.sentence) }
                    } label: {
                        Label("Sentence Hint", systemImage: "lightbulb")
                    }
                    .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.hintGold))

                    Button {
                        wordIndex += 1
                        resetWord()
                    } label: {
                        Label("Next Word", systemImage: "arrow.right.circle.fill")
                    }
                    .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.artCoral))
                }

                Text("Words finished this time: \(finishedCount) ⭐")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.inkSecondary)
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .studioCard(accent: Color(hex: category.accentHex))
        }
        .onAppear {
            fieldFocused = true
            speech.speak(practiceWord.word.lowercased())
        }
        .overlay {
            if let celebration {
                CelebrationOverlay(title: "Perfect spelling! ⌨️",
                                   message: celebration,
                                   starsEarned: 1) {
                    self.celebration = nil
                    wordIndex += 1
                    resetWord()
                }
            }
        }
    }

    private func tileForeground(typed: Character?, answer: Character) -> Color {
        guard let typed else { return StudioTheme.inkPrimary }
        return typed == answer ? .white : StudioTheme.artCoral
    }

    private func tileBackground(typed: Character?, answer: Character) -> Color {
        guard let typed else { return Color.white }
        return typed == answer ? StudioTheme.successGreen : StudioTheme.artCoralSoft
    }

    private func resetWord() {
        typed = ""
        showSentenceHint = false
        showSpellingHelp = false
        fieldFocused = true
        speech.speak(practiceWord.word.lowercased())
    }

    private func wordFinished() {
        finishedCount += 1
        appState.addStars(1)
        speech.speak("\(practiceWord.word.lowercased()). \(practiceWord.sentence)")
        celebration = "You typed \(practiceWord.word). “\(practiceWord.sentence)”"
    }
}

// MARK: - Free writing with starters and stamps

struct FreeWritingView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var speech: SpeechService

    @State private var text: String = ""
    @State private var celebration: String? = nil
    @FocusState private var fieldFocused: Bool

    private var trimmed: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Write anything you like. Start with a helper, add stamps, then listen to your words.")
                .font(.system(.title3, design: .rounded))
                .foregroundStyle(StudioTheme.inkSecondary)

            ScrollView(.horizontal, showsIndicators: false) {
              HStack(spacing: 10) {
                ForEach(WordStudioLibrary.quickStarters, id: \.self) { starter in
                    ChoiceChip(text: starter.trimmingCharacters(in: .whitespaces) + "…",
                               accent: StudioTheme.wordLavender,
                               isSelected: text.hasPrefix(starter)) {
                        text = starter
                        fieldFocused = true
                    }
                }
              }
            }

            TextEditor(text: $text)
                .font(.system(size: 30, design: .rounded))
                .focused($fieldFocused)
                .frame(minHeight: 220)
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
                .overlay(RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(StudioTheme.wordLavender.opacity(0.35), lineWidth: 1.5))
                .scrollContentBackground(.hidden)

            HStack(spacing: 8) {
                Text("Stamps:")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.inkSecondary)
                ForEach(WordStudioLibrary.stampEmojis, id: \.self) { stamp in
                    Button {
                        text += (text.isEmpty || text.hasSuffix(" ") ? "" : " ") + stamp + " "
                        fieldFocused = true
                    } label: {
                        Text(stamp).font(.system(size: 30))
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 12) {
                Button {
                    speech.speak(trimmed)
                } label: {
                    Label("Listen to My Writing", systemImage: "speaker.wave.2.fill")
                }
                .buttonStyle(StudioPillButtonStyle(background: StudioTheme.wordLavender))
                .disabled(trimmed.isEmpty)
                .opacity(trimmed.isEmpty ? 0.45 : 1)

                Button {
                    speech.speak(trimmed, slower: true)
                } label: {
                    Label("Slowly", systemImage: "tortoise.fill")
                }
                .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.wordLavender))
                .disabled(trimmed.isEmpty)
                .opacity(trimmed.isEmpty ? 0.45 : 1)

                Spacer()

                Button {
                    text = ""
                } label: {
                    Label("Clear", systemImage: "trash")
                }
                .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.artCoral))
                .disabled(text.isEmpty)

                Button {
                    appState.addSentence(SavedSentence(
                        text: trimmed, emoji: "✏️", sceneTitle: "My Writing"
                    ))
                    appState.addStars(2)
                    celebration = "Your writing is saved in your book."
                    speech.speak("Saved! \(trimmed)")
                } label: {
                    Label("Save Writing", systemImage: "heart.fill")
                }
                .buttonStyle(StudioPillButtonStyle(background: StudioTheme.successGreen))
                .disabled(trimmed.isEmpty)
                .opacity(trimmed.isEmpty ? 0.45 : 1)
            }
        }
        .padding(24)
        .studioCard(accent: StudioTheme.wordLavender)
        .overlay {
            if let celebration {
                CelebrationOverlay(title: "Saved! ✏️",
                                   message: celebration,
                                   starsEarned: 2) {
                    self.celebration = nil
                }
            }
        }
    }
}
