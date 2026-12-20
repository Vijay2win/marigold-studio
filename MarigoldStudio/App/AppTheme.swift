import SwiftUI

enum StudioTheme {
    // Warm studio cream canvas & surfaces
    static let background = Color(hex: "FFFBF5")
    static let backgroundWarm = Color(hex: "FFF4E8")
    static let cardSurface = Color.white
    static let surfaceMuted = Color(hex: "F5EFE6")

    // Typography inks
    static let inkPrimary = Color(hex: "2D2638")
    static let inkSecondary = Color(hex: "665D75")

    // Room accents (pastel-vibrant, age-appropriate for 5th grade)
    static let artCoral = Color(hex: "E86A5E")
    static let artCoralSoft = Color(hex: "FDEAE7")

    static let crosswordTeal = Color(hex: "2A9D8F")
    static let crosswordTealSoft = Color(hex: "E3F5F2")

    static let wordLavender = Color(hex: "7C5CBF")
    static let wordLavenderSoft = Color(hex: "EFE9FA")

    static let mathAmber = Color(hex: "C77414")
    static let mathAmberSoft = Color(hex: "FDF1DF")

    static let patternMint = Color(hex: "3B9E78")
    static let patternMintSoft = Color(hex: "E4F6EE")

    static let galleryRose = Color(hex: "D45E8A")
    static let galleryRoseSoft = Color(hex: "FCEAF1")

    static let bookBlue = Color(hex: "4A7EC7")
    static let bookBlueSoft = Color(hex: "E8F0FC")

    static let brainIndigo = Color(hex: "5B5BD6")
    static let brainIndigoSoft = Color(hex: "E9E9FB")

    static let tracePlum = Color(hex: "A64D79")
    static let tracePlumSoft = Color(hex: "F7E8F0")

    static let dictationMagenta = Color(hex: "B83A8C")
    static let dictationMagentaSoft = Color(hex: "FAE7F3")

    // Semantic feedback
    static let successGreen = Color(hex: "2E9B62")
    static let successGreenSoft = Color(hex: "E2F6EB")
    static let hintGold = Color(hex: "A8740F")
    static let hintGoldSoft = Color(hex: "FEF6E1")
    static let borderSoft = Color(hex: "E9E0D5")
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        let r, g, b, a: UInt64
        switch cleaned.count {
        case 6:
            (r, g, b, a) = (value >> 16, (value >> 8) & 0xFF, value & 0xFF, 255)
        case 8:
            (r, g, b, a) = ((value >> 24) & 0xFF, (value >> 16) & 0xFF, (value >> 8) & 0xFF, value & 0xFF)
        default:
            (r, g, b, a) = (124, 92, 191, 255)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

struct StudioCardModifier: ViewModifier {
    var accent: Color = StudioTheme.borderSoft
    var cornerRadius: CGFloat = 28
    var background: Color = StudioTheme.cardSurface
    var lineWidth: CGFloat = 1.5

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(background)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(accent.opacity(0.28), lineWidth: lineWidth)
            )
            .shadow(color: accent.opacity(0.14), radius: 16, x: 0, y: 7)
    }
}

extension Color {
    /// Playful two-stop gradient from this color to a lighter tint.
    var studioGradient: LinearGradient {
        LinearGradient(colors: [self, opacity(0.72)],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

extension View {
    func studioCard(
        accent: Color = StudioTheme.borderSoft,
        cornerRadius: CGFloat = 24,
        background: Color = StudioTheme.cardSurface,
        lineWidth: CGFloat = 1.5
    ) -> some View {
        modifier(StudioCardModifier(
            accent: accent,
            cornerRadius: cornerRadius,
            background: background,
            lineWidth: lineWidth
        ))
    }
}

struct StudioPillButtonStyle: ButtonStyle {
    var background: Color
    var foreground: Color = .white
    var horizontalPadding: CGFloat = 20
    var verticalPadding: CGFloat = 12

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline, design: .rounded).weight(.semibold))
            .foregroundStyle(foreground)
            .padding(.horizontal, horizontalPadding)
            .padding(.vertical, verticalPadding)
            .background(
                Capsule(style: .continuous)
                    .fill(background.studioGradient)
                    .opacity(configuration.isPressed ? 0.82 : 1.0)
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
    }
}

struct StudioSoftButtonStyle: ButtonStyle {
    var tint: Color
    var horizontalPadding: CGFloat = 16
    var verticalPadding: CGFloat = 10

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.subheadline, design: .rounded).weight(.semibold))
            .foregroundStyle(tint)
            .padding(.horizontal, horizontalPadding)
            .padding(.vertical, verticalPadding)
            .background(
                Capsule(style: .continuous)
                    .fill(tint.opacity(configuration.isPressed ? 0.22 : 0.12))
            )
            .overlay(
                Capsule(style: .continuous)
                    .strokeBorder(tint.opacity(0.25), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
    }
}
