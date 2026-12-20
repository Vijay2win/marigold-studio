import SwiftUI

enum StudioRoom: String, CaseIterable, Identifiable {
    case art
    case words
    case dictation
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
        case .dictation: return "Listen & Type"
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
        case .dictation: return "Hear a sentence, type it on the keyboard"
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
        case .dictation: return "🎧"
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
        case .dictation: return StudioTheme.dictationMagenta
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
        case .dictation: return StudioTheme.dictationMagentaSoft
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
    @State private var showSettings = false

    private var todaysIdea: String {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return ArtIdeaLibrary.prompt(at: day)
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    ideaCard
                    roomGrid
                    footerNote
                }
                .padding(20)
                .frame(maxWidth: 1180)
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
        case .dictation: DictationView()
        case .math: MathView()
        case .patterns: PatternView()
        case .gallery: GalleryView()
        case .stories: StoryView()
        case .games: BrainGamesView()
        case .trace: TraceView()
        }
    }

    /// One compact row: greeting, stars, and a single Settings button.
    /// Slow voice, sound, and voice choice live inside Settings.
    private var header: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Hello, Shanvi! 🌼")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(StudioTheme.tracePlum.studioGradient)
                Text("What would you like to do today? Pick a room. · \(nextMilestoneText)")
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(StudioTheme.inkSecondary)
                    .lineLimit(1)
            }
            Spacer()
            StarBadge(stars: appState.stars)
            Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 52, height: 52)
                    .background(Circle().fill(StudioTheme.tracePlum.studioGradient))
                    .shadow(color: StudioTheme.tracePlum.opacity(0.35),
                            radius: 10, x: 0, y: 5)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Settings")
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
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
                .font(.system(size: 30))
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
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .studioCard(accent: StudioTheme.hintGold, background: StudioTheme.hintGoldSoft)
    }

    private var roomGrid: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 280), spacing: 16)],
            spacing: 16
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
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(room.emoji)
                    .font(.system(size: 40))
                    .frame(width: 68, height: 68)
                    .background(RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(LinearGradient(colors: [room.softBackground,
                                                      room.accent.opacity(0.28)],
                                             startPoint: .topLeading,
                                             endPoint: .bottomTrailing)))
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
        .padding(18)
        .frame(maxWidth: .infinity, minHeight: 208, alignment: .topLeading)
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
            progressText("\(ColoringCatalog.pages.count) pictures to color · \(ArtIdeaLibrary.prompts.count) ideas",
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
        case .dictation:
            progressText("5 levels · levels up by itself 🚀",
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


/// All grown-up controls in one place: sound, slow voice, reading
/// voice, and replaying the welcome card.
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var speech: SpeechService
    @EnvironmentObject private var appState: AppState
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome = false
    @State private var showVoiceHelp = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    settingRow(emoji: "🔊", title: "Sound",
                               subtitle: speech.isMuted ? "Voices are off" : "Voices read aloud") {
                        Toggle("", isOn: Binding(
                            get: { !speech.isMuted },
                            set: { speech.isMuted = !$0 }))
                            .labelsHidden()
                            .tint(StudioTheme.successGreen)
                    }
                    settingRow(emoji: "🐢", title: "Slow voice",
                               subtitle: "Reads words and sentences slowly") {
                        Toggle("", isOn: $speech.isSlowMode)
                            .labelsHidden()
                            .tint(StudioTheme.bookBlue)
                    }
                    settingRow(emoji: "🎙️", title: "Reading voice",
                               subtitle: speech.hasNaturalVoice
                                   ? "\(speech.voiceName) \(speech.voiceQuality >= 3 ? "(Premium)" : "(Enhanced)")"
                                   : "Built-in voice (robotic)") {
                        if speech.hasNaturalVoice {
                            Button("Hear it") {
                                speech.speak("Hello! I will read your stories and sentences out loud.")
                            }
                            .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.bookBlue))
                        } else {
                            Button("Get a nicer voice") { showVoiceHelp = true }
                                .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.tracePlum))
                        }
                    }
                    settingRow(emoji: "⭐", title: "Stars",
                               subtitle: "\(appState.stars) stars earned so far") {
                        Button("Hear welcome again") {
                            hasSeenWelcome = false
                            dismiss()
                        }
                        .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.hintGold))
                    }
                    Text("Everything is saved on this iPad only. No timers, no losing — just play, repeat, and enjoy. 💜")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(StudioTheme.inkSecondary)
                }
                .padding(24)
            }
            .studioPage()
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.system(.headline, design: .rounded).weight(.bold))
                }
            }
            .sheet(isPresented: $showVoiceHelp) {
                VoiceHelpView()
            }
            .onAppear { speech.refreshVoice() }
        }
    }

    private func settingRow<Control: View>(emoji: String, title: String,
                                           subtitle: String,
                                           @ViewBuilder control: () -> Control) -> some View {
        HStack(spacing: 16) {
            Text(emoji)
                .font(.system(size: 30))
                .frame(width: 56, height: 56)
                .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(StudioTheme.tracePlumSoft))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .foregroundStyle(StudioTheme.inkPrimary)
                Text(subtitle)
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(StudioTheme.inkSecondary)
            }
            Spacer()
            control()
        }
        .padding(16)
        .studioCard(accent: StudioTheme.tracePlum)
    }
}
