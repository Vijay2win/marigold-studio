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
        case .art: return "Paint"
        case .crossword: return "Crossword"
        case .words: return "Words"
        case .dictation: return "Listen & Type"
        case .math: return "Math"
        case .patterns: return "Patterns"
        case .gallery: return "My Pictures"
        case .stories: return "Stories"
        case .games: return "Games"
        case .trace: return "Trace"
        }
    }

    var subtitle: String {
        switch self {
        case .art: return "Paint and color"
        case .crossword: return "Find the words"
        case .words: return "Build sentences"
        case .dictation: return "Listen and type"
        case .math: return "Numbers and help"
        case .patterns: return "Color the squares"
        case .gallery: return "Your saved work"
        case .stories: return "Read and listen"
        case .games: return "Match and sort"
        case .trace: return "Trace the words"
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



    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    roomGrid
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
                Text("Pick one and play!")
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





    private var roomGrid: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 300), spacing: 18)],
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
                    .font(.system(size: 56))
                    .frame(width: 88, height: 88)
                    .background(RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(LinearGradient(colors: [room.softBackground,
                                                      room.accent.opacity(0.28)],
                                             startPoint: .topLeading,
                                             endPoint: .bottomTrailing)))
                Spacer()
            }
            Text(room.title)
                .font(.system(size: 34, design: .rounded).weight(.bold))
                .foregroundStyle(StudioTheme.inkPrimary)
            Text(room.subtitle)
                .font(.system(.title3, design: .rounded))
                .foregroundStyle(StudioTheme.inkSecondary)
                .multilineTextAlignment(.leading)
        }
        .padding(18)
        .frame(maxWidth: .infinity, minHeight: 190, alignment: .topLeading)
        .studioCard(accent: room.accent)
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
                               subtitle: speech.hasKokoroVoice
                                   ? "Kokoro neural voice (\(speech.kokoroStatus))"
                                   : (speech.hasNaturalVoice
                                      ? "\(speech.voiceName) \(speech.voiceQuality >= 3 ? "(Premium)" : "(Enhanced)")"
                                      : "Built-in voice (robotic)")) {
                        if speech.hasKokoroVoice || speech.hasNaturalVoice {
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
