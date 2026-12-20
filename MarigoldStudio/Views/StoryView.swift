import SwiftUI

/// Read-along stories: tap any sentence to hear it, read the whole story
/// aloud, then answer four gentle questions, one at a time. Tapping sentences in order is
/// a calm, repeatable routine that builds sentence sense.
struct StoryView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var speech: SpeechService

    @State private var selectedStory: ReadAlongStory? = nil
    @State private var highlightedSentence: Int? = nil
    @State private var pickedChoice: Int? = nil
    @State private var questionIndex = 0
    @State private var advanceToken = 0
    @State private var finishedStories: Set<String> = []
    @State private var celebration: String? = nil

    var body: some View {
        Group {
            if let story = selectedStory {
                storyReader(story)
            } else {
                storyPicker
            }
        }
        .onDisappear { advanceToken += 1 }
        .studioPage()
        .navigationTitle("Stories")
        .navigationBarTitleDisplayMode(.inline)
        .studioHomeButton()
        .overlay {
            if let celebration {
                CelebrationOverlay(title: "Great reading! 📖🎉",
                                   message: celebration,
                                   starsEarned: 3) {
                    self.celebration = nil
                }
            }
        }
    }

    private var storyPicker: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                RoomHeader(emoji: "📖", title: "Stories",
                           subtitle: "Read and listen",
                           accent: StudioTheme.bookBlue)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 300), spacing: 20)], spacing: 20) {
                    ForEach(StoryLibrary.stories) { story in
                        Button {
                            open(story)
                        } label: {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text(story.emoji).font(.system(size: 48))
                                    Spacer()
                                    if finishedStories.contains(story.id) {
                                        Label("Read", systemImage: "checkmark.seal.fill")
                                            .font(.system(.subheadline, design: .rounded).weight(.bold))
                                            .foregroundStyle(StudioTheme.successGreen)
                                    }
                                }
                                Text(story.title)
                                    .font(.system(.title2, design: .rounded).weight(.bold))
                                    .foregroundStyle(StudioTheme.inkPrimary)
                                    .multilineTextAlignment(.leading)
                                Text("\(story.sentences.count) sentences · \(story.questions.count) questions")
                                    .font(.system(.headline, design: .rounded))
                                    .foregroundStyle(StudioTheme.inkSecondary)
                            }
                            .padding(22)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .studioCard(accent: Color(hex: story.accentHex))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: 1100)
            .frame(maxWidth: .infinity)
        }
    }

    private func storyReader(_ story: ReadAlongStory) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                HStack(spacing: 14) {
                    Button {
                        advanceToken += 1
                        selectedStory = nil
                        speech.stop()
                    } label: {
                        Label("All Stories", systemImage: "chevron.left")
                    }
                    .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.bookBlue))
                    Text("\(story.emoji) \(story.title)")
                        .font(.system(.largeTitle, design: .rounded).weight(.bold))
                        .foregroundStyle(StudioTheme.inkPrimary)
                    Spacer()
                    Button {
                        speech.speak(story.sentences.joined(separator: " "))
                    } label: {
                        Label("Read Whole Story", systemImage: "speaker.wave.2.fill")
                    }
                    .buttonStyle(StudioPillButtonStyle(background: StudioTheme.bookBlue))
                    Button {
                        speech.speak(story.sentences.joined(separator: " "), slower: true)
                    } label: {
                        Label("Slowly", systemImage: "tortoise.fill")
                    }
                    .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.bookBlue))
                }

                Text("Tap a sentence to hear it. Then read it out loud yourself. 💜")
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(StudioTheme.inkSecondary)

                VStack(spacing: 14) {
                    ForEach(Array(story.sentences.enumerated()), id: \.offset) { index, sentence in
                        Button {
                            highlightedSentence = index
                            speech.speak(sentence)
                        } label: {
                            HStack(spacing: 16) {
                                Text("\(index + 1)")
                                    .font(.system(.headline, design: .rounded).weight(.bold))
                                    .foregroundStyle(.white)
                                    .frame(width: 38, height: 38)
                                    .background(Circle().fill(Color(hex: story.accentHex)))
                                Text(sentence)
                                    .font(.system(size: 30, weight: .semibold, design: .rounded))
                                    .foregroundStyle(StudioTheme.inkPrimary)
                                    .multilineTextAlignment(.leading)
                                Spacer()
                                Image(systemName: "speaker.wave.2.fill")
                                    .font(.system(size: 24))
                                    .foregroundStyle(Color(hex: story.accentHex).opacity(0.7))
                            }
                            .padding(20)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(highlightedSentence == index
                                      ? Color(hex: story.accentHex).opacity(0.13)
                                      : Color.white))
                            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .strokeBorder(Color(hex: story.accentHex).opacity(
                                    highlightedSentence == index ? 0.65 : 0.2),
                                    lineWidth: highlightedSentence == index ? 2.5 : 1.2))
                        }
                        .buttonStyle(.plain)
                    }
                }

                questionCard(story)
            }
            .padding(16)
            .frame(maxWidth: 1000)
            .frame(maxWidth: .infinity)
        }
    }

    private func questionCard(_ story: ReadAlongStory) -> some View {
        let question = story.questions[min(questionIndex, story.questions.count - 1)]
        return VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Text("🤔").font(.system(size: 34))
                VStack(alignment: .leading, spacing: 4) {
                    Text("Question \(questionIndex + 1) of \(story.questions.count)")
                        .font(.system(.headline, design: .rounded).weight(.bold))
                        .foregroundStyle(StudioTheme.inkSecondary)
                    Text(question.question)
                        .font(.system(.title2, design: .rounded).weight(.bold))
                        .foregroundStyle(StudioTheme.inkPrimary)
                }
                Spacer()
                SpeakButton(text: question.question, tint: StudioTheme.bookBlue)
            }
            HStack(spacing: 14) {
                ForEach(Array(question.choices.enumerated()), id: \.offset) { index, choice in
                    Button {
                        answer(story, choice: index)
                    } label: {
                        HStack(spacing: 8) {
                            if pickedChoice == index {
                                Image(systemName: index == question.correctIndex
                                      ? "checkmark.circle.fill" : "arrow.counterclockwise.circle.fill")
                            }
                            Text(choice)
                                .font(.system(.title3, design: .rounded).weight(.bold))
                        }
                        .foregroundStyle(choiceForeground(question, index: index))
                        .padding(.horizontal, 22)
                        .padding(.vertical, 16)
                        .frame(maxWidth: .infinity)
                        .background(RoundedRectangle(cornerRadius: 18)
                            .fill(choiceBackground(question, index: index)))
                        .overlay(RoundedRectangle(cornerRadius: 18)
                            .strokeBorder(StudioTheme.bookBlue.opacity(0.35), lineWidth: 1.5))
                    }
                    .buttonStyle(.plain)
                }
            }
            if let pickedChoice {
                Text(pickedChoice == question.correctIndex
                     ? "Yes! Great remembering. 🌟"
                     : "Good try! Listen to the story again and pick another answer.")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(pickedChoice == question.correctIndex
                                     ? StudioTheme.successGreen : StudioTheme.artCoral)
            }
        }
        .padding(22)
        .studioCard(accent: StudioTheme.bookBlue, background: StudioTheme.bookBlueSoft)
    }

    private func choiceForeground(_ question: StoryQuestion, index: Int) -> Color {
        guard pickedChoice == index else { return StudioTheme.inkPrimary }
        return index == question.correctIndex ? .white : StudioTheme.artCoral
    }

    private func choiceBackground(_ question: StoryQuestion, index: Int) -> Color {
        guard pickedChoice == index else { return Color.white }
        return index == question.correctIndex
            ? StudioTheme.successGreen : StudioTheme.artCoralSoft
    }

    private func open(_ story: ReadAlongStory) {
        advanceToken += 1
        selectedStory = story
        highlightedSentence = nil
        pickedChoice = nil
        questionIndex = 0
    }

    private func answer(_ story: ReadAlongStory, choice: Int) {
        let question = story.questions[min(questionIndex, story.questions.count - 1)]
        // Ignore taps while a correct answer is celebrating / advancing.
        if let pickedChoice, pickedChoice == question.correctIndex { return }
        pickedChoice = choice
        if choice == question.correctIndex {
            let isLast = questionIndex >= story.questions.count - 1
            speech.speak(isLast ? "Yes! Great remembering. You finished all the questions!"
                                : "Yes! Great remembering.")
            advanceToken += 1
            let token = advanceToken
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                guard token == advanceToken, selectedStory?.id == story.id else { return }
                if isLast {
                    if !finishedStories.contains(story.id) {
                        finishedStories.insert(story.id)
                        appState.addStars(3)
                    }
                    celebration = "You answered all \(story.questions.count) questions about \(story.title). Wonderful reading!"
                } else {
                    questionIndex += 1
                    pickedChoice = nil
                    speech.speak(story.questions[questionIndex].question)
                }
            }
        } else {
            speech.speak("Good try! Listen to the story again and pick another answer.")
        }
    }
}
