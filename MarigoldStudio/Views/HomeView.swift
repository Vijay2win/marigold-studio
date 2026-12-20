import SwiftUI

enum StudioRoom: String, CaseIterable, Identifiable {
    case art
    case words
    case crossword
    case stories
    case math
    case patterns
    case games
    case trace
    case gallery

    var id: String { rawValue }

    var title: String {
        switch self {
        case .art: return "Art Studio"
        case .crossword: return "Crossword Corner"
        case .words: return "Word Studio"
        case .math: return "Math Meadow"
        case .patterns: return "Pattern Play"
        case .gallery: return "My Gallery & Book"
        case .stories: return "Story Corner"
        case .games: return "Brain Games"
        case .trace: return "Trace & Write"
        }
    }

    var subtitle: String {
        switch self {
        case .art: return "Paint, color, and save your pictures"
        case .crossword: return "Find the words, with friendly hints"
        case .words: return "Build sentences and type words"
        case .math: return "Numbers with step-by-step help"
        case .patterns: return "Color repeating patterns, square by square"
        case .gallery: return "Your paintings and sentences, all saved"
        case .stories: return "Read-along stories, tap and listen"
        case .games: return "Memory matching and sorting games"
        case .trace: return "Trace letters, numbers, and words"
        }
    }

    var emoji: String {
        switch self {
        case .art: return "🎨"
        case .crossword: return "🧩"
        case .words: return "💬"
        case .math: return "🔢"
        case .patterns: return "🌈"
        case .gallery: return "🖼️"
        case .stories: return "📖"
        case .games: return "🧠"
        case .trace: return "✍️"
        }
    }

    var accent: Color {
        switch self {
        case .art: return StudioTheme.artCoral
        case .crossword: return StudioTheme.crosswordTeal
        case .words: return StudioTheme.wordLavender
        case .math: return StudioTheme.mathAmber
        case .patterns: return StudioTheme.patternMint
        case .gallery: return StudioTheme.galleryRose
        case .stories: return StudioTheme.bookBlue
        case .games: return StudioTheme.brainIndigo
        case .trace: return StudioTheme.tracePlum
        }
    }

    var softBackground: Color {
        switch self {
        case .art: return StudioTheme.artCoralSoft
        case .crossword: return StudioTheme.crosswordTealSoft
        case .words: return StudioTheme.wordLavenderSoft
        case .math: return StudioTheme.mathAmberSoft
        case .patterns: return StudioTheme.patternMintSoft
        case .gallery: return StudioTheme.galleryRoseSoft
        case .stories: return StudioTheme.bookBlueSoft
        case .games: return StudioTheme.brainIndigoSoft
        case .trace: return StudioTheme.tracePlumSoft
        }
    }
}

struct HomeView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var speech: SpeechService
    @State private var path: [StudioRoom] = []
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome = false
    @State private var showVoiceHelp = false

    private var todaysIdea: String {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return ArtIdeaLibrary.prompt(at: day)
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    header
                    ideaCard
                    roomGrid
                    footerNote
                }
                .padding(32)
                .frame(maxWidth: 1100)
                .frame(maxWidth: .infinity)
            }
            .studioPage()
            .navigationBarHidden(true)
            .navigationDestination(for: StudioRoom.self) { room in
                roomView(room)
            }
            .sheet(isPresented: .constant(!hasSeenWelcome)) {
                WelcomeView {
                    hasSeenWelcome = true
                }
                .interactiveDismissDisabled()
            }
        }
    }

    @ViewBuilder
    private func roomView(_ room: StudioRoom) -> some View {
        switch room {
        case .art: ArtStudioView()
        case .crossword: CrosswordView()
        case .words: WordStudioView()
        case .math: MathView()
        case .patterns: PatternView()
        case .gallery: GalleryView()
        case .stories: StoryView()
        case .games: BrainGamesView()
        case .trace: TraceView()
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Hello, Shanvi! 🌼")
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .foregroundStyle(StudioTheme.inkPrimary)
                Text("What would you like to do today? Pick a room.")
                    .font(.system(.title2, design: .rounded))
                    .foregroundStyle(StudioTheme.inkSecondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 12) {
                StarBadge(stars: appState.stars)
                Text(nextMilestoneText)
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.inkSecondary)
                HStack(spacing: 10) {
                    Button {
                        speech.isSlowMode.toggle()
                    } label: {
                        Label(speech.isSlowMode ? "Slow voice on" : "Slow voice",
                              systemImage: "tortoise.fill")
                    }
                    .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.bookBlue))

                    Button {
                        speech.isMuted.toggle()
                    } label: {
                        Label(speech.isMuted ? "Sound off" : "Sound on",
                              systemImage: speech.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                    }
                    .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.bookBlue))
                }
                if speech.hasNaturalVoice {
                    Text("Voice: \(speech.voiceName) \(speech.voiceQuality >= 3 ? "(Premium)" : "(Enhanced)")")
                        .font(.system(.subheadline, design: .rounded).weight(.semibold))
                        .foregroundStyle(StudioTheme.inkSecondary)
                } else {
                    Button {
                        showVoiceHelp = true
                    } label: {
                        Label("Get a nicer voice", systemImage: "waveform")
                    }
                    .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.tracePlum))
                }
            }
        }
        .sheet(isPresented: $showVoiceHelp) {
            VoiceHelpView()
        }
        .onAppear { speech.refreshVoice() }
    }

    private var nextMilestoneText: String {
        let milestones = [10, 25, 50, 100, 200, 350, 500, 750, 1000]
        if let next = milestones.first(where: { $0 > appState.stars }) {
            return "\(next - appState.stars) stars to \(next)! 🌟"
        }
        return "Star superstar! 🌟"
    }

    private var ideaCard: some View {
        HStack(spacing: 18) {
            Text("💡")
                .font(.system(size: 40))
            VStack(alignment: .leading, spacing: 4) {
                Text("Today's idea")
                    .font(.system(.headline, design: .rounded).weight(.bold))
                    .foregroundStyle(StudioTheme.hintGold)
                Text(todaysIdea)
                    .font(.system(.title3, design: .rounded))
                    .foregroundStyle(StudioTheme.inkPrimary)
            }
            Spacer()
            SpeakButton(text: todaysIdea, tint: StudioTheme.hintGold)
            Button("Paint it") {
                let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
                appState.pendingArtIdeaIndex = day % ArtIdeaLibrary.prompts.count
                path.append(.art)
            }
                .buttonStyle(StudioPillButtonStyle(background: StudioTheme.artCoral))
        }
        .padding(22)
        .studioCard(accent: StudioTheme.hintGold, background: StudioTheme.hintGoldSoft)
    }

    private var roomGrid: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 300), spacing: 22)],
            spacing: 22
        ) {
            ForEach(StudioRoom.allCases) { room in
                Button {
                    path.append(room)
                } label: {
                    roomCard(room)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(room.title). \(room.subtitle)")
            }
        }
    }

    private func roomCard(_ room: StudioRoom) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(room.emoji)
                    .font(.system(size: 52))
                    .frame(width: 88, height: 88)
                    .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(room.softBackground))
                Spacer()
                Image(systemName: "chevron.right.circle.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(room.accent.opacity(0.55))
            }
            Text(room.title)
                .font(.system(.title, design: .rounded).weight(.bold))
                .foregroundStyle(StudioTheme.inkPrimary)
            Text(room.subtitle)
                .font(.system(.title3, design: .rounded))
                .foregroundStyle(StudioTheme.inkSecondary)
                .multilineTextAlignment(.leading)
            progressLine(for: room)
        }
        .padding(24)
        .frame(maxWidth: .infinity, minHeight: 252, alignment: .topLeading)
        .studioCard(accent: room.accent)
    }

    @ViewBuilder
    private func progressLine(for room: StudioRoom) -> some View {
        switch room {
        case .crossword:
            progressText("\(appState.completedCrosswords.count) of \(CrosswordLibrary.puzzles.count) puzzles finished",
                         accent: room.accent)
        case .patterns:
            progressText("\(appState.completedPatterns.count) of \(PixelArtLibrary.templates.count) patterns finished",
                         accent: room.accent)
        case .gallery:
            progressText("\(appState.savedArtworks.count) paintings · \(appState.savedSentences.count) sentences saved",
                         accent: room.accent)
        case .stories:
            progressText("\(StoryLibrary.stories.count) stories to read and hear",
                         accent: room.accent)
        case .art:
            progressText("\(ColoringTemplate.allCases.count) pictures to color · \(ArtIdeaLibrary.prompts.count) ideas",
                         accent: room.accent)
        case .words:
            progressText("\(WordStudioLibrary.scenes.count) scenes · \(WordStudioLibrary.categories.flatMap { $0.words }.count) words to type",
                         accent: room.accent)
        case .math:
            progressText("\(MathTopic.allCases.count) topics, endless problems",
                         accent: room.accent)
        case .games:
            progressText("Memory match · sorting game",
                         accent: room.accent)
        case .trace:
            progressText("Letters · numbers · words",
                         accent: room.accent)
        }
    }

    private func progressText(_ text: String, accent: Color) -> some View {
        Text(text)
            .font(.system(.subheadline, design: .rounded).weight(.semibold))
            .foregroundStyle(accent)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Capsule().fill(accent.opacity(0.12)))
    }

    private var footerNote: some View {
        Text("Everything you make is saved on this iPad. No timers, no losing — just play, repeat, and enjoy. 💜")
            .font(.system(.subheadline, design: .rounded))
            .foregroundStyle(StudioTheme.inkSecondary)
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.top, 4)
    }
}

#Preview {
    HomeView()
        .environmentObject(AppState())
        .environmentObject(SpeechService())
}


/// How to download a natural Premium voice. Apps cannot download
/// voices themselves; this is a one-time iPad Settings step.
struct VoiceHelpView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var speech: SpeechService

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("🎙️ A nicer reading voice")
                .font(.system(.title, design: .rounded).weight(.bold))
                .foregroundStyle(StudioTheme.inkPrimary)
            Text("The built-in voice sounds robotic. Apple offers free Premium voices that sound like a real person reading. Download one once and this app will use it automatically.")
                .font(.system(.title3, design: .rounded))
                .foregroundStyle(StudioTheme.inkSecondary)

            VStack(alignment: .leading, spacing: 14) {
                step(1, "Open the iPad Settings app")
                step(2, "Tap Accessibility, then Spoken Content (or Read & Speak)")
                step(3, "Tap Voices, then English")
                step(4, "Download Ava (Premium) or Zoe (Premium) — about 100-400 MB, use Wi-Fi")
                step(5, "Come back here. The app finds the new voice by itself")
            }
            .padding(20)
            .studioCard(accent: StudioTheme.tracePlum)

            HStack {
                Button("Hear the current voice") {
                    speech.speak("Hello! I will read your stories and sentences out loud.")
                }
                .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.bookBlue))
                Spacer()
                Button("Done") { dismiss() }
                    .buttonStyle(StudioPillButtonStyle(background: StudioTheme.successGreen))
            }
        }
        .padding(32)
        .frame(maxWidth: 640)
        .studioPage()
        .onAppear { speech.refreshVoice() }
    }

    private func step(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text("\(number)")
                .font(.system(.headline, design: .rounded).weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 34, height: 34)
                .background(Circle().fill(StudioTheme.tracePlum))
            Text(text)
                .font(.system(.title3, design: .rounded))
                .foregroundStyle(StudioTheme.inkPrimary)
            Spacer()
        }
    }
}
