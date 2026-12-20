import SwiftUI

struct PatternView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var speech: SpeechService

    @State private var template: PixelArtTemplate = PixelArtLibrary.templates[0]
    @State private var grid: [[Int]] = []
    @State private var selectedColor: PixelColor = .coral
    @State private var showNumbers: Bool = true
    @State private var peek: Bool = false
    @State private var celebration: (message: String, stars: Int)? = nil
    @State private var didAwardStars = false

    private var correctCount: Int {
        var count = 0
        for row in 0..<template.size {
            for col in 0..<template.size where template.grid[row][col] != 0 {
                if cell(row, col) == template.grid[row][col] { count += 1 }
            }
        }
        return count
    }

    private var isComplete: Bool {
        correctCount == template.filledCount && template.filledCount > 0
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                RoomHeader(emoji: "🌈", title: "Pattern Play",
                           subtitle: "Color each square by its number. Slow and steady, square by square.",
                           accent: StudioTheme.patternMint)
                templatePicker
                HStack(alignment: .top, spacing: 24) {
                    board
                    sidePanel
                }
            }
            .padding(28)
            .frame(maxWidth: 1100)
            .frame(maxWidth: .infinity)
        }
        .studioPage()
        .navigationTitle("Pattern Play")
        .navigationBarTitleDisplayMode(.inline)
        .studioHomeButton()
        .onAppear {
            if grid.isEmpty { resetGrid() }
        }
        .overlay {
            if let celebration {
                CelebrationOverlay(title: "Pattern Complete! 🌈🎉",
                                   message: celebration.message,
                                   starsEarned: celebration.stars) {
                    self.celebration = nil
                }
            }
        }
    }

    private var templatePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(PixelArtLibrary.templates) { item in
                    ChoiceChip(
                        text: item.title + (appState.completedPatterns.contains(item.id) ? " ✓" : ""),
                        emoji: item.emoji,
                        accent: StudioTheme.patternMint,
                        isSelected: template.id == item.id
                    ) {
                        template = item
                        resetGrid()
                    }
                }
            }
            .padding(.vertical, 2)
        }
    }

    private var board: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let cell = side / CGFloat(template.size)
            VStack(spacing: 4) {
                ForEach(0..<template.size, id: \.self) { row in
                    HStack(spacing: 4) {
                        ForEach(0..<template.size, id: \.self) { col in
                            boardCell(row: row, col: col, size: cell - 4)
                        }
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let col = Int(value.location.x / cell)
                        let row = Int(value.location.y / cell)
                        paint(row: row, col: col)
                    }
            )
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: 620, maxHeight: 620)
        .padding(18)
        .studioCard(accent: StudioTheme.patternMint)
    }

    @ViewBuilder
    private func boardCell(row: Int, col: Int, size: CGFloat) -> some View {
        let target = template.grid[row][col]
        let painted = cell(row, col)
        let shown = peek ? target : painted
        ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(shown == 0 ? StudioTheme.surfaceMuted.opacity(0.5)
                                 : (PixelColor(rawValue: shown)?.color ?? .white))
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(StudioTheme.borderSoft, lineWidth: 1)
            if showNumbers && target != 0 && painted != target {
                Text("\(target)")
                    .font(.system(size: size * 0.4, weight: .bold, design: .rounded))
                    .foregroundStyle(StudioTheme.inkSecondary.opacity(0.75))
            }
            if painted == target && target != 0 {
                Image(systemName: "checkmark")
                    .font(.system(size: size * 0.34, weight: .bold))
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
        .frame(width: size, height: size)
    }

    private var sidePanel: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("\(template.emoji) \(template.title)")
                .font(.system(.title, design: .rounded).weight(.bold))
                .foregroundStyle(StudioTheme.inkPrimary)

            VStack(alignment: .leading, spacing: 8) {
                Text("\(correctCount) of \(template.filledCount) squares colored")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.patternMint)
                ProgressView(value: Double(correctCount),
                             total: Double(max(template.filledCount, 1)))
                    .tint(StudioTheme.patternMint)
                    .scaleEffect(y: 2.2)
            }

            Text("Pick a color, then tap or drag on the squares with that number.")
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(StudioTheme.inkSecondary)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 104), spacing: 10)], spacing: 10) {
                ForEach(PixelColor.allCases) { color in
                    Button {
                        selectedColor = color
                    } label: {
                        HStack(spacing: 8) {
                            if color == .empty {
                                Image(systemName: "eraser.fill")
                                    .foregroundStyle(StudioTheme.inkSecondary)
                            } else {
                                Circle()
                                    .fill(color.color)
                                    .frame(width: 26, height: 26)
                                    .overlay(Circle().strokeBorder(StudioTheme.borderSoft, lineWidth: 1))
                                Text("\(color.rawValue)")
                                    .font(.system(.headline, design: .rounded).weight(.bold))
                                    .foregroundStyle(StudioTheme.inkPrimary)
                            }
                            Text(color.name)
                                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                                .foregroundStyle(StudioTheme.inkPrimary)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 14)
                            .fill(selectedColor == color
                                  ? StudioTheme.patternMintSoft : Color.white))
                        .overlay(RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(selectedColor == color
                                          ? StudioTheme.patternMint : StudioTheme.borderSoft,
                                          lineWidth: selectedColor == color ? 2.5 : 1.2))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(color == .empty ? "Eraser" : "\(color.name), number \(color.rawValue)")
                }
            }

            Toggle(isOn: $showNumbers) {
                Text("Show numbers")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
            }
            .tint(StudioTheme.patternMint)

            HStack(spacing: 12) {
                Button {
                    peek.toggle()
                } label: {
                    Label(peek ? "Hide Picture" : "Peek at Picture",
                          systemImage: peek ? "eye.slash" : "eye")
                }
                .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.bookBlue))

                Button {
                    resetGrid()
                } label: {
                    Label("Start Over", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.artCoral))
            }

            SpeakButton(text: "Color the \(template.title) pattern. Pick a color, then tap the squares with that number.",
                        tint: StudioTheme.patternMint, label: "Hear How to Play")
        }
        .padding(22)
        .frame(width: 380)
        .studioCard(accent: StudioTheme.patternMint)
    }

    private func cell(_ row: Int, _ col: Int) -> Int {
        guard row >= 0, row < grid.count, col >= 0, col < grid[row].count else { return 0 }
        return grid[row][col]
    }

    private func paint(row: Int, col: Int) {
        guard row >= 0, row < template.size, col >= 0, col < template.size,
              grid.count == template.size else { return }
        guard grid[row][col] != selectedColor.rawValue else { return }
        grid[row][col] = selectedColor.rawValue
        if isComplete && !didAwardStars {
            didAwardStars = true
            var stars = 0
            if !appState.completedPatterns.contains(template.id) {
                stars = 4
                appState.addStars(4)
            }
            appState.markPatternComplete(template.id)
            speech.speak("You finished the \(template.title) pattern! Beautiful colors, Shanvi!")
            celebration = ("You colored every square of \(template.title). Beautiful!",
                           stars)
        }
    }

    private func resetGrid() {
        grid = Array(repeating: Array(repeating: 0, count: template.size),
                     count: template.size)
        peek = false
        didAwardStars = false
    }
}
