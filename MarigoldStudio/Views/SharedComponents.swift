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
            speech.speak(text)
        } label: {
            Label(label, systemImage: speech.isSpeaking ? "speaker.wave.3.fill" : "speaker.wave.2.fill")
        }
        .buttonStyle(StudioSoftButtonStyle(tint: tint))
        .accessibilityLabel("Listen: \(text)")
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
    let emoji: String
    let title: String
    let subtitle: String
    let accent: Color

    var body: some View {
        HStack(spacing: 16) {
            Text(emoji)
                .font(.system(size: 44))
                .frame(width: 76, height: 76)
                .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(accent.opacity(0.14)))
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(.largeTitle, design: .rounded).weight(.bold))
                    .foregroundStyle(StudioTheme.inkPrimary)
                Text(subtitle)
                    .font(.system(.title3, design: .rounded))
                    .foregroundStyle(StudioTheme.inkSecondary)
            }
            Spacer()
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
                            .animation(.spring(response: 0.5, dampingFraction: 0.55).delay(Double(i) * 0.14), value: appeared)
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
            .background(
                Capsule(style: .continuous)
                    .fill(isSelected ? accent : accent.opacity(0.12))
            )
            .overlay(
                Capsule(style: .continuous)
                    .strokeBorder(accent.opacity(isSelected ? 0 : 0.3), lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}

extension View {
    /// Standard warm studio page background.
    func studioPage() -> some View {
        background(StudioTheme.background.ignoresSafeArea())
    }
}
