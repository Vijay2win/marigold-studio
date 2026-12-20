import PencilKit
import SwiftUI
import UIKit

/// Trace big letters, numbers, and words with a finger or Apple Pencil.
/// Calm repetition that builds handwriting confidence.
struct TraceView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var speech: SpeechService

    enum Mode: String, CaseIterable, Identifiable {
        case letters = "Letters"
        case numbers = "Numbers"
        case words = "Words"
        var id: String { rawValue }
        var emoji: String {
            switch self {
            case .letters: return "🔤"
            case .numbers: return "🔢"
            case .words: return "💬"
            }
        }
    }

    static let traceWords = [
        "cat", "sun", "art", "love", "star", "moon", "book", "fish",
        "tree", "cake", "rainbow", "flower", "happy", "paint", "family"
    ]

    @State private var mode: Mode = .letters
    @State private var index: Int = 0
    @State private var canvasView = PKCanvasView()
    @State private var tracedCount: Int = 0
    @State private var celebration: String? = nil

    private var items: [String] {
        switch mode {
        case .letters:
            return (0..<26).map { String(UnicodeScalar(UInt8(65 + $0))) }
        case .numbers:
            return (0...20).map { "\($0)" }
        case .words:
            return Self.traceWords
        }
    }

    private var current: String {
        items[index % items.count]
    }

    private var spokenCurrent: String {
        switch mode {
        case .letters: return "Letter \(current)"
        case .numbers: return "Number \(current)"
        case .words: return current
        }
    }

    var body: some View {
        VStack(spacing: 18) {
            RoomHeader(emoji: "✍️", title: "Trace & Write",
                       subtitle: "Trace over the big letters with your finger or Apple Pencil",
                       accent: StudioTheme.tracePlum)

            HStack(spacing: 12) {
                ForEach(Mode.allCases) { item in
                    ChoiceChip(text: item.rawValue, emoji: item.emoji,
                               accent: StudioTheme.tracePlum,
                               isSelected: mode == item) {
                        mode = item
                        index = 0
                        clearCanvas()
                    }
                }
                Spacer()
                Text("Traced this time: \(tracedCount) ⭐")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.inkSecondary)
            }

            traceCanvas

            HStack(spacing: 14) {
                Button {
                    index = (index - 1 + items.count) % items.count
                    clearCanvas()
                    speech.speak(spokenCurrent)
                } label: {
                    Label("Back", systemImage: "chevron.left")
                }
                .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.tracePlum))

                SpeakButton(text: spokenCurrent, tint: StudioTheme.tracePlum,
                            label: "Hear It")

                Button {
                    clearCanvas()
                } label: {
                    Label("Clear", systemImage: "eraser.fill")
                }
                .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.bookBlue))

                Spacer()

                Button {
                    tracedCount += 1
                    appState.addStars(1)
                    speech.speak("Beautiful tracing! \(spokenCurrent).")
                    if tracedCount % 10 == 0 {
                        celebration = "You traced \(tracedCount) things. Wonderful handwriting practice!"
                    }
                    index = (index + 1) % items.count
                    clearCanvas()
                } label: {
                    Label("I Traced It! Next", systemImage: "checkmark.circle.fill")
                }
                .buttonStyle(StudioPillButtonStyle(background: StudioTheme.successGreen))
            }

            letterStrip
        }
        .padding(16)
        .studioPage()
        .navigationTitle("Trace & Write")
        .navigationBarTitleDisplayMode(.inline)
        .studioHomeButton()
        .overlay {
            if let celebration {
                CelebrationOverlay(title: "Wonderful Tracing! ✍️",
                                   message: celebration,
                                   starsEarned: 10) {
                    self.celebration = nil
                }
            }
        }
    }

    private var traceCanvas: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.white)
            // Guide lines like handwriting paper
            VStack(spacing: 0) {
                Spacer()
                Rectangle().fill(StudioTheme.tracePlum.opacity(0.25)).frame(height: 2)
                Spacer()
                Rectangle().fill(StudioTheme.bookBlue.opacity(0.35)).frame(height: 2.5)
            }
            .padding(.horizontal, 30)
            Text(current)
                .font(.system(size: current.count > 4 ? 170 : 300,
                              weight: .bold, design: .rounded))
                .foregroundStyle(StudioTheme.tracePlum.opacity(0.22))
                .minimumScaleFactor(0.4)
                .lineLimit(1)
                .padding(.horizontal, 40)
            PaintingCanvas(
                canvasView: $canvasView,
                tool: PKInkingTool(.marker, color: UIColor(StudioTheme.wordLavender), width: 16)
            )
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(StudioTheme.tracePlum.opacity(0.3), lineWidth: 2)
        )
        .shadow(color: StudioTheme.inkPrimary.opacity(0.07), radius: 14, x: 0, y: 6)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var letterStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(Array(items.enumerated()), id: \.offset) { itemIndex, item in
                    Button {
                        index = itemIndex
                        clearCanvas()
                        speech.speak(mode == .letters ? "Letter \(item)" : item)
                    } label: {
                        Text(item)
                            .font(.system(.title3, design: .rounded).weight(.bold))
                            .foregroundStyle(itemIndex == index % items.count
                                             ? .white : StudioTheme.inkPrimary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(Capsule().fill(itemIndex == index % items.count
                                                       ? StudioTheme.tracePlum
                                                       : StudioTheme.tracePlumSoft))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func clearCanvas() {
        canvasView.drawing = PKDrawing()
    }
}
