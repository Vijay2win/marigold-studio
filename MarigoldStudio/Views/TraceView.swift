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
        case sentences = "Sentences"
        var id: String { rawValue }
        var emoji: String {
            switch self {
            case .letters: return "🔤"
            case .numbers: return "🔢"
            case .words: return "💬"
            case .sentences: return "📝"
            }
        }
    }

    static let traceWords = [
        "cat", "sun", "art", "love", "star", "moon", "book", "fish",
        "tree", "cake", "rainbow", "flower", "happy", "paint", "family",
        "garden", "butterfly", "ocean", "mountain", "friend", "school",
        "music", "dance", "smile", "dream", "color", "bright", "gentle",
        "wonder", "morning", "sunset", "kitten", "puppy", "elephant",
        "giraffe", "peacock", "marigold", "festival", "journey", "treasure"
    ]

    /// Full sentences to trace in cursive: everyday language she can
    /// also say out loud after tracing.
    static let traceSentences = [
        "I love to paint.",
        "The sun is shining today.",
        "I see a rainbow in the sky.",
        "My family loves me.",
        "I am happy and kind.",
        "The butterfly is beautiful.",
        "We play in the garden.",
        "I like to read books.",
        "The ocean waves are blue.",
        "I can write my name.",
        "Today is a wonderful day.",
        "I love music and dancing.",
        "The flowers smell sweet.",
        "We are going on a trip.",
        "I see stars in the night sky.",
        "My teacher helps me learn.",
        "I like to eat mangoes.",
        "The kitten is soft and small.",
        "We swim in the pool.",
        "I draw pictures with colors.",
        "The mountains are tall.",
        "I am brave and strong.",
        "We celebrate with lights.",
        "I love my school friends.",
        "The moon glows at night.",
        "I can do hard things.",
        "We bake a yummy cake.",
        "The peacock has bright feathers.",
        "I write words every day.",
        "My heart is full of love.",
        "We watch the sunset together.",
        "I am proud of my work.",
        "The garden has marigold flowers.",
        "I speak with my own voice.",
        "Every day I learn something new.",
        "I am a wonderful artist."
    ]

    @State private var mode: Mode = .words
    @State private var index: Int = 0
    @State private var canvasView = PKCanvasView()
    @State private var tracedCount: Int = 0
    @State private var celebration: String? = nil
    @State private var isCursive = true
    @State private var canvasSize: CGSize = .zero
    @State private var guidePoints: [CGPoint] = []
    @State private var praise: String? = nil
    @State private var completedCurrent = false
    @State private var checkTask: Task<Void, Never>? = nil
    @State private var finishTask: Task<Void, Never>? = nil
    @State private var praiseIndex = 0

    /// Big, silly, joyful praise, spoken out loud. Rotates so it
    /// never sounds like a robot repeating itself.
    static let praises = [
        "WOW, Shanvi! That tracing is SUPERSTAR beautiful!",
        "Hooray hooray! You did it! Amazing writing!",
        "Look at those letters dance! Fantastic job!",
        "You are a tracing champion! Yahoo!",
        "Brilliant! Your handwriting is shining like a star!",
        "Ta-da! Perfect tracing, artist!",
        "Wow wow wow! That looks wonderful!",
        "You traced it like a pro! High five!",
        "Sparkly, swirly, beautiful! Great work!",
        "That is award-winning handwriting, Shanvi!",
        "Hippity hooray! You finished it!",
        "Your letters are so happy and neat!",
        "Incredible! You are getting better and better!",
        "Bravo bravo! What beautiful writing!",
        "You did it all by yourself! So proud of you!",
        "Magic fingers! That tracing is gorgeous!"
    ]

    private var items: [String] {
        switch mode {
        case .letters:
            return (0..<26).map { String(UnicodeScalar(UInt8(65 + $0))) }
        case .numbers:
            return (0...20).map { "\($0)" }
        case .words:
            return Self.traceWords
        case .sentences:
            return Self.traceSentences
        }
    }

    private var current: String {
        items[index % items.count]
    }

    private var spokenCurrent: String {
        switch mode {
        case .letters: return "Letter \(current)"
        case .numbers: return "Number \(current)"
        case .words, .sentences: return current
        }
    }

    var body: some View {
        VStack(spacing: 18) {
            RoomHeader(emoji: "✍️", title: "Trace & Write",
                       subtitle: "Trace letters, words, and cursive sentences",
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
                ChoiceChip(text: "Cursive", emoji: "🖋️",
                           accent: StudioTheme.tracePlum,
                           isSelected: isCursive) {
                    isCursive.toggle()
                    clearCanvas()
                }
                Spacer()
                Text("Traced: \(tracedCount) ⭐")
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
                    finishCurrent(autoDetected: false)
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
        .overlay(alignment: .top) {
            if let praise {
                Text(praise)
                    .font(.system(.title, design: .rounded).weight(.bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 16)
                    .background(Capsule().fill(
                        LinearGradient(colors: [StudioTheme.tracePlum,
                                                StudioTheme.artCoral],
                                       startPoint: .leading,
                                       endPoint: .trailing)))
                    .shadow(radius: 12, y: 5)
                    .padding(.top, 70)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.6), value: praise)
        .onDisappear {
            checkTask?.cancel()
            finishTask?.cancel()
        }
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
                .font(guideFont)
                .foregroundStyle(StudioTheme.tracePlum.opacity(0.25))
                .minimumScaleFactor(0.35)
                .multilineTextAlignment(.center)
                .lineLimit(mode == .sentences ? 3 : 1)
                .padding(.horizontal, 48)
            PaintingCanvas(
                canvasView: $canvasView,
                tool: PKInkingTool(.marker, color: UIColor(StudioTheme.wordLavender), width: 16),
                zoomable: false,
                onDrawingChanged: { scheduleCoverageCheck() }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(StudioTheme.tracePlum.opacity(0.3), lineWidth: 2)
        )
        .shadow(color: StudioTheme.inkPrimary.opacity(0.07), radius: 14, x: 0, y: 6)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            GeometryReader { geo in
                Color.clear
                    .onAppear {
                        canvasSize = geo.size
                        rebuildGuidePoints()
                    }
                    .onChange(of: geo.size) { _, newValue in
                        canvasSize = newValue
                        rebuildGuidePoints()
                    }
                    .onChange(of: current) { _, _ in rebuildGuidePoints() }
                    .onChange(of: isCursive) { _, _ in rebuildGuidePoints() }
            }
        )
    }

    private var guideFont: Font {
        let size: CGFloat
        switch mode {
        case .letters, .numbers: size = 300
        case .words: size = current.count > 6 ? 150 : 190
        case .sentences: size = 92
        }
        if isCursive {
            // Snell Roundhand ships with iOS; falls back gracefully.
            return .custom("SnellRoundhand-Bold", size: size)
        }
        return .system(size: size, weight: .bold, design: .rounded)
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
                        Text(mode == .sentences ? "\(itemIndex + 1)" : item)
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
        // Any manual navigation (Back, mode, letter strip, Clear)
        // cancels a pending praise-then-advance, so it cannot jump
        // past the word she just chose or speak over it.
        finishTask?.cancel()
        finishTask = nil
        praise = nil
        canvasView.drawing = PKDrawing()
        completedCurrent = false
    }

    /// Celebrate, award stars, clear the page, show the next word.
    private func finishCurrent(autoDetected: Bool) {
        guard !completedCurrent else { return }
        completedCurrent = true
        tracedCount += 1
        appState.addStars(autoDetected ? 2 : 1)
        let message = Self.praises[praiseIndex % Self.praises.count]
        praiseIndex += 1
        praise = "🎉 " + message
        speech.speak(message + " You traced: " + spokenCurrent)
        if tracedCount % 10 == 0 {
            celebration = "You traced \(tracedCount) things. Wonderful handwriting practice!"
        }
        finishTask?.cancel()
        finishTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(2.6))
            guard !Task.isCancelled else { return }
            praise = nil
            index = (index + 1) % items.count
            clearCanvas()
            speech.speak("Next one: " + spokenCurrent)
        }
    }

    private func scheduleCoverageCheck() {
        guard !completedCurrent else { return }
        checkTask?.cancel()
        checkTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(700))
            guard !Task.isCancelled else { return }
            if tracingCoverage() >= 0.5 {
                finishCurrent(autoDetected: true)
            }
        }
    }

    /// Fraction of guide-letter sample points that her strokes have
    /// covered. Generous radius: this is encouragement, not grading.
    private func tracingCoverage() -> Double {
        guard guidePoints.count > 20 else { return 0 }
        var strokePoints: [CGPoint] = []
        for stroke in canvasView.drawing.strokes {
            let locations = stroke.path.map { $0.location }
            for i in locations.indices {
                strokePoints.append(locations[i])
                if i + 1 < locations.count {
                    let a = locations[i], b = locations[i + 1]
                    let steps = max(1, Int(hypot(b.x - a.x, b.y - a.y) / 8))
                    for step in 1..<steps {
                        let t = CGFloat(step) / CGFloat(steps)
                        strokePoints.append(CGPoint(
                            x: a.x + (b.x - a.x) * t,
                            y: a.y + (b.y - a.y) * t))
                    }
                }
            }
        }
        guard strokePoints.count > 30 else { return 0 }
        let radius: CGFloat = 42
        var covered = 0
        for point in guidePoints {
            if strokePoints.contains(where: {
                abs($0.x - point.x) <= radius
                    && abs($0.y - point.y) <= radius
                    && hypot($0.x - point.x, $0.y - point.y) <= radius
            }) {
                covered += 1
            }
        }
        return Double(covered) / Double(guidePoints.count)
    }

    /// Sample points along the guide word, from a rendered mask of
    /// exactly the text she sees.
    private func rebuildGuidePoints() {
        guard canvasSize.width > 50, canvasSize.height > 50 else { return }
        let renderer = ImageRenderer(
            content: ZStack {
                Color.white
                Text(current)
                    .font(guideFont)
                    .foregroundStyle(Color.black)
                    .minimumScaleFactor(0.35)
                    .multilineTextAlignment(.center)
                    .lineLimit(mode == .sentences ? 3 : 1)
                    .padding(.horizontal, 48)
            }
            .frame(width: canvasSize.width, height: canvasSize.height))
        renderer.scale = 0.5
        guard let image = renderer.uiImage,
              let cgImage = image.cgImage else { return }
        let width = cgImage.width, height = cgImage.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        guard let context = CGContext(
            data: &pixels, width: width, height: height,
            bitsPerComponent: 8, bytesPerRow: width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { return }
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        var points: [CGPoint] = []
        let step = 5
        for y in stride(from: 0, to: height, by: step) {
            for x in stride(from: 0, to: width, by: step) {
                let offset = (y * width + x) * 4
                if pixels[offset] < 110 {
                    points.append(CGPoint(
                        x: CGFloat(x) / CGFloat(width) * canvasSize.width,
                        y: CGFloat(y) / CGFloat(height) * canvasSize.height))
                }
            }
        }
        guidePoints = points
    }
}
