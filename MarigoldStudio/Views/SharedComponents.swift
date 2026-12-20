import SwiftUI

/// Big friendly speak button used everywhere so the learner can always hear
/// a word, clue, or sentence read aloud.
struct SpeakButton: View {
    @EnvironmentObject private var speech: SpeechService
    let text: String
    var tint: Color = StudioTheme.wordLavender
    var label: String = "Listen"

    var body: some View {
        Button {
            if speech.isSpeaking {
                speech.stop()
            } else {
                speech.speak(text)
            }
        } label: {
            Label(speech.isSpeaking ? "Stop" : label,
                  systemImage: speech.isSpeaking ? "stop.circle.fill" : "speaker.wave.2.fill")
        }
        .buttonStyle(StudioSoftButtonStyle(tint: tint))
        .accessibilityLabel(speech.isSpeaking ? "Stop speaking" : "Listen: \(text)")
    }
}

struct StarBadge: View {
    let stars: Int

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "star.fill")
                .foregroundStyle(StudioTheme.hintGold)
            Text("\(stars)")
                .font(.system(.headline, design: .rounded).weight(.bold))
                .foregroundStyle(StudioTheme.inkPrimary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Capsule().fill(StudioTheme.hintGoldSoft))
        .overlay(Capsule().strokeBorder(StudioTheme.hintGold.opacity(0.35), lineWidth: 1))
        .accessibilityLabel("\(stars) stars earned")
    }
}

struct RoomHeader: View {
    @EnvironmentObject private var speech: SpeechService
    let emoji: String
    let title: String
    let subtitle: String
    let accent: Color

    /// Slim one-line header so rooms keep their screen for content.
    var body: some View {
        HStack(spacing: 12) {
            Text(emoji)
                .font(.system(size: 30))
                .frame(width: 52, height: 52)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(accent.opacity(0.16)))
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .foregroundStyle(StudioTheme.inkPrimary)
                Text(subtitle)
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(StudioTheme.inkSecondary)
                    .lineLimit(1)
            }
            Spacer()
            Button {
                speech.speak("\(title). \(subtitle)")
            } label: {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(accent)
                    .frame(width: 46, height: 46)
                    .background(Circle().fill(accent.opacity(0.14)))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Hear about \(title)")
        }
    }
}

/// Gentle celebration overlay: stars pop in, a kind message, tap to continue.
/// No timers, no losing, nothing flashes fast.
struct CelebrationOverlay: View {
    let title: String
    let message: String
    let starsEarned: Int
    let onDone: () -> Void

    @State private var appeared = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Color.black.opacity(0.28)
                .ignoresSafeArea()
                .onTapGesture { onDone() }
            VStack(spacing: 18) {
                HStack(spacing: 10) {
                    ForEach(0..<3, id: \.self) { i in
                        Image(systemName: "star.fill")
                            .font(.system(size: i == 1 ? 58 : 42))
                            .foregroundStyle(StudioTheme.hintGold)
                            .scaleEffect(appeared ? 1 : 0.2)
                            .opacity(appeared ? 1 : 0)
                            .animation(reduceMotion ? nil : .spring(response: 0.5, dampingFraction: 0.55).delay(Double(i) * 0.14), value: appeared)
                    }
                }
                Text(title)
                    .font(.system(.largeTitle, design: .rounded).weight(.bold))
                    .foregroundStyle(StudioTheme.inkPrimary)
                    .multilineTextAlignment(.center)
                Text(message)
                    .font(.system(.title3, design: .rounded))
                    .foregroundStyle(StudioTheme.inkSecondary)
                    .multilineTextAlignment(.center)
                if starsEarned > 0 {
                    Text("+\(starsEarned) stars")
                        .font(.system(.headline, design: .rounded).weight(.bold))
                        .foregroundStyle(StudioTheme.hintGold)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(StudioTheme.hintGoldSoft))
                }
                Button("Keep Playing") { onDone() }
                    .buttonStyle(StudioPillButtonStyle(background: StudioTheme.successGreen))
            }
            .padding(36)
            .frame(maxWidth: 480)
            .studioCard(accent: StudioTheme.hintGold, cornerRadius: 32)
            .padding(24)
        }
        .onAppear { appeared = true }
    }
}

/// A selectable chip used for sentence parts, topics, palettes, and filters.
struct ChoiceChip: View {
    let text: String
    var emoji: String? = nil
    let accent: Color
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let emoji { Text(emoji) }
                Text(text)
                    .font(.system(.headline, design: .rounded).weight(.semibold))
            }
            .foregroundStyle(isSelected ? .white : StudioTheme.inkPrimary)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .frame(minHeight: 48)
            .background(
                Capsule(style: .continuous)
                    .fill(isSelected
                          ? AnyShapeStyle(accent.studioGradient)
                          : AnyShapeStyle(accent.opacity(0.12)))
            )
            .overlay(
                Capsule(style: .continuous)
                    .strokeBorder(accent.opacity(isSelected ? 0 : 0.3), lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
        .sensoryFeedback(.selection, trigger: isSelected)
    }
}

extension View {
    /// Standard warm studio page background.
    func studioPage() -> some View {
        background(StudioTheme.background.ignoresSafeArea())
    }
}


/// Big, obvious way back home from any room. The system back chevron
/// alone is small and easy to miss, so every room gets this pill.
struct StudioHomeButtonModifier: ViewModifier {
    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        content
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Label("Home", systemImage: "house.fill")
                            .font(.system(.headline, design: .rounded).weight(.bold))
                    }
                    .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.tracePlum))
                    .accessibilityLabel("Back to home")
                }
            }
    }
}

extension View {
    func studioHomeButton() -> some View {
        modifier(StudioHomeButtonModifier())
    }
}

/// First-launch welcome: what this place is, in three calm points.
/// Shown once; the grown-up note explains sound and saving.
struct WelcomeView: View {
    @EnvironmentObject private var speech: SpeechService
    let onStart: () -> Void

    var body: some View {
        VStack(spacing: 26) {
            Text("🌼")
                .font(.system(size: 84))
            Text("Welcome to Marigold Studio!")
                .font(.system(size: 40, weight: .bold, design: .rounded))
                .foregroundStyle(StudioTheme.inkPrimary)
                .multilineTextAlignment(.center)

            VStack(alignment: .leading, spacing: 18) {
                welcomeRow(emoji: "🎨", text: "Pick any room: paint, read, play, and learn.")
                welcomeRow(emoji: "🔊", text: "Tap a speaker button to hear words read aloud.")
                welcomeRow(emoji: "⭐", text: "Earn stars. There are no timers and no losing.")
            }
            .padding(24)
            .studioCard(accent: StudioTheme.tracePlum)

            Button {
                speech.speak("Welcome to Marigold Studio! Pick any room to paint, read, play, and learn.")
            } label: {
                Label("Hear This", systemImage: "speaker.wave.2.fill")
            }
            .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.bookBlue))

            Button("Start Playing") {
                onStart()
            }
            .buttonStyle(StudioPillButtonStyle(background: StudioTheme.successGreen,
                                               horizontalPadding: 36,
                                               verticalPadding: 16))

            Text("For grown-ups: everything is saved on this iPad only. Sound and slow-voice controls are on the home screen.")
                .font(.system(.footnote, design: .rounded))
                .foregroundStyle(StudioTheme.inkSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(36)
        .frame(maxWidth: 620)
        .studioPage()
    }

    private func welcomeRow(emoji: String, text: String) -> some View {
        HStack(spacing: 16) {
            Text(emoji).font(.system(size: 36))
            Text(text)
                .font(.system(.title3, design: .rounded).weight(.semibold))
                .foregroundStyle(StudioTheme.inkPrimary)
            Spacer()
        }
    }
}
