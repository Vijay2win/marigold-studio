import SwiftUI

struct CrosswordView: View {
    @EnvironmentObject private var appState: AppState
    @State private var selectedPuzzle: CrosswordPuzzle? = nil

    var body: some View {
        Group {
            if let puzzle = selectedPuzzle {
                CrosswordPlayView(puzzle: puzzle) {
                    selectedPuzzle = nil
                }
            } else {
                puzzlePicker
            }
        }
        .studioPage()
        .navigationTitle("Crossword Corner")
        .navigationBarTitleDisplayMode(.inline)
        .studioHomeButton()
    }

    private var puzzlePicker: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                RoomHeader(emoji: "🧩", title: "Crossword Corner",
                           subtitle: "Pick a puzzle. Hints and a word bank will help you find every word.",
                           accent: StudioTheme.crosswordTeal)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 280), spacing: 20)], spacing: 20) {
                    ForEach(CrosswordLibrary.puzzles) { puzzle in
                        Button {
                            selectedPuzzle = puzzle
                        } label: {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text(puzzle.themeEmoji).font(.system(size: 46))
                                    Spacer()
                                    if appState.completedCrosswords.contains(puzzle.id) {
                                        Label("Finished", systemImage: "checkmark.seal.fill")
                                            .font(.system(.subheadline, design: .rounded).weight(.bold))
                                            .foregroundStyle(StudioTheme.successGreen)
                                    }
                                }
                                Text(puzzle.title)
                                    .font(.system(.title2, design: .rounded).weight(.bold))
                                    .foregroundStyle(StudioTheme.inkPrimary)
                                Text("\(puzzle.clues.count) words to find")
                                    .font(.system(.headline, design: .rounded))
                                    .foregroundStyle(StudioTheme.inkSecondary)
                            }
                            .padding(22)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .studioCard(accent: Color(hex: puzzle.accentHex))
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
}

// MARK: - Playing one puzzle

struct CrosswordPlayView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var speech: SpeechService

    let puzzle: CrosswordPuzzle
    let onBack: () -> Void

    @State private var entries: [String: String] = [:]          // coord key -> letter
    @State private var selectedClueID: String? = nil
    @State private var selectedCoord: CrosswordCellCoord? = nil
    @State private var revealedHints: Set<String> = []          // clue ids with hint shown
    @State private var showWordBank = false
    @State private var wrongKeys: Set<String> = []
    @State private var correctKeys: Set<String> = []
    @State private var celebration: (title: String, message: String, stars: Int)? = nil
    @State private var didAwardStars = false
    @State private var praisedClueIDs: Set<String> = []
    @State private var praise: String? = nil
    @State private var praiseIndex = 0

    /// Spoken appreciation for every finished word, rotating so it
    /// always sounds fresh and exciting.
    static let wordPraises = [
        "You are AMAZING, Shanvi!",
        "Wow! Great work! Yay!",
        "You can do ANYTHING!",
        "Fantastic spelling, superstar!",
        "Hooray! You found the word!",
        "Brilliant! Your brain is shining!",
        "Yay yay yay! Perfect!",
        "You are a word wizard!",
        "Incredible! Keep going, champion!",
        "Wow, that was super smart!",
        "Bravo! Beautiful spelling!",
        "You did it! I am so proud of you!",
        "Spectacular! Another word conquered!",
        "Hip hip hooray! Great job!",
        "You are unstoppable, Shanvi!",
        "Magnificent! What a clever girl!"
    ]

    private var solution: [[Character?]] { puzzle.solutionGrid() }
    private var cellNumbers: [String: Int] { puzzle.cellNumbers() }

    private var selectedClue: CrosswordClue? {
        puzzle.clues.first { $0.id == selectedClueID }
    }

    private var filledCount: Int {
        entries.values.filter { !$0.isEmpty }.count
    }

    private var totalCells: Int {
        solution.flatMap { $0 }.filter { $0 != nil }.count
    }

    var body: some View {
        GeometryReader { geo in
            Group {
                if geo.size.width >= 1000 {
                    HStack(alignment: .top, spacing: 24) {
                        leftColumn
                        ScrollView { rightColumn }
                            .frame(width: 380)
                    }
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 24) {
                            leftColumn
                            rightColumn
                        }
                    }
                }
            }
            .padding(16)
        }
        .onAppear {
            if selectedClueID == nil, let first = puzzle.clues.first {
                select(clue: first)
            }
        }
        .overlay(alignment: .top) {
            if let praise {
                Text(praise)
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 26)
                    .padding(.vertical, 14)
                    .background(Capsule().fill(
                        LinearGradient(colors: [StudioTheme.crosswordTeal,
                                                StudioTheme.successGreen],
                                       startPoint: .leading,
                                       endPoint: .trailing)))
                    .shadow(radius: 12, y: 5)
                    .padding(.top, 56)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.6), value: praise)
        .overlay {
            if let celebration {
                CelebrationOverlay(title: celebration.title,
                                   message: celebration.message,
                                   starsEarned: celebration.stars) {
                    self.celebration = nil
                }
            }
        }
    }

    // MARK: Left: grid + keyboard

    private var leftColumn: some View {
        VStack(spacing: 18) {
            HStack(spacing: 14) {
                Button {
                    onBack()
                } label: {
                    Label("All Puzzles", systemImage: "chevron.left")
                }
                .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.crosswordTeal))
                Text("\(puzzle.themeEmoji) \(puzzle.title)")
                    .font(.system(.title, design: .rounded).weight(.bold))
                    .foregroundStyle(StudioTheme.inkPrimary)
                Spacer()
                Text("\(filledCount) of \(totalCells) letters")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.crosswordTeal)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(StudioTheme.crosswordTealSoft))
            }
            grid
            keyboard
        }
        .frame(maxWidth: .infinity)
    }

    private var grid: some View {
        GeometryReader { geo in
            let cell = min(geo.size.width / CGFloat(puzzle.cols),
                           geo.size.height / CGFloat(puzzle.rows))
            VStack(spacing: 3) {
                ForEach(0..<puzzle.rows, id: \.self) { row in
                    HStack(spacing: 3) {
                        ForEach(0..<puzzle.cols, id: \.self) { col in
                            cellView(row: row, col: col, size: cell - 3)
                        }
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .frame(maxHeight: 520)
        .padding(16)
        .studioCard(accent: StudioTheme.crosswordTeal)
    }

    @ViewBuilder
    private func cellView(row: Int, col: Int, size: CGFloat) -> some View {
        let coord = CrosswordCellCoord(row: row, col: col)
        if solution[row][col] == nil {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(StudioTheme.surfaceMuted.opacity(0.55))
                .frame(width: size, height: size)
        } else {
            let inSelectedClue = selectedClue.map { puzzle.clueCells(for: $0).contains(coord) } ?? false
            let isSelected = selectedCoord == coord
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(cellBackground(coord: coord, inClue: inSelectedClue, isSelected: isSelected))
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(isSelected ? StudioTheme.crosswordTeal : StudioTheme.borderSoft,
                                  lineWidth: isSelected ? 3 : 1.2)
                if let number = cellNumbers[coord.key] {
                    Text("\(number)")
                        .font(.system(size: max(10, size * 0.24), weight: .bold, design: .rounded))
                        .foregroundStyle(StudioTheme.inkSecondary)
                        .padding(.leading, 4)
                        .padding(.top, 2)
                }
                Text(entries[coord.key] ?? "")
                    .font(.system(size: size * 0.52, weight: .bold, design: .rounded))
                    .foregroundStyle(wrongKeys.contains(coord.key)
                                     ? StudioTheme.artCoral : StudioTheme.inkPrimary)
                    .frame(width: size, height: size)
            }
            .frame(width: size, height: size)
            .contentShape(Rectangle())
            .onTapGesture { tapCell(coord) }
            .accessibilityLabel("Row \(row + 1), column \(col + 1)\(entries[coord.key].map { ", letter \($0)" } ?? ", empty")")
        }
    }

    private func cellBackground(coord: CrosswordCellCoord, inClue: Bool, isSelected: Bool) -> Color {
        if correctKeys.contains(coord.key) { return StudioTheme.successGreenSoft }
        if isSelected { return StudioTheme.hintGoldSoft }
        if inClue { return StudioTheme.crosswordTealSoft }
        return .white
    }

    private var keyboard: some View {
        VStack(spacing: 8) {
            ForEach(["QWERTYUIOP", "ASDFGHJKL", "ZXCVBNM"], id: \.self) { rowLetters in
                HStack(spacing: 7) {
                    ForEach(Array(rowLetters), id: \.self) { letter in
                        Button {
                            typeLetter(String(letter))
                        } label: {
                            Text(String(letter))
                                .font(.system(.title3, design: .rounded).weight(.bold))
                                .foregroundStyle(StudioTheme.inkPrimary)
                                .frame(maxWidth: .infinity, minHeight: 56)
                                .background(RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(Color.white))
                                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .strokeBorder(StudioTheme.borderSoft, lineWidth: 1.2))
                        }
                        .buttonStyle(.plain)
                    }
                    if rowLetters == "ZXCVBNM" {
                        Button {
                            backspace()
                        } label: {
                            Image(systemName: "delete.left.fill")
                                .font(.system(.title3))
                                .foregroundStyle(StudioTheme.artCoral)
                                .frame(width: 64, height: 56)
                                .background(RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(StudioTheme.artCoralSoft))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Delete letter")
                    }
                }
            }
        }
        .padding(16)
        .studioCard(accent: StudioTheme.crosswordTeal)
    }

    // MARK: Right: clue panel

    private var rightColumn: some View {
        VStack(alignment: .leading, spacing: 18) {
            if let clue = selectedClue {
                cluePanel(clue)
            }
            clueList
        }
        .padding(.trailing, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func cluePanel(_ clue: CrosswordClue) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Text(clue.emoji).font(.system(size: 36))
                Text("\(clue.number) \(clue.direction.label)")
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .foregroundStyle(StudioTheme.crosswordTeal)
                Spacer()
                Text("\(clue.answer.count) letters")
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.inkSecondary)
            }
            Text(clue.clue)
                .font(.system(.title3, design: .rounded))
                .foregroundStyle(StudioTheme.inkPrimary)

            // Letter slots for the current word
            HStack(spacing: 6) {
                ForEach(Array(puzzle.clueCells(for: clue).enumerated()), id: \.offset) { _, coord in
                    Text(entries[coord.key] ?? "·")
                        .font(.system(.title2, design: .rounded).weight(.bold))
                        .foregroundStyle(selectedCoord == coord
                                         ? StudioTheme.crosswordTeal : StudioTheme.inkPrimary)
                        .frame(width: 40, height: 48)
                        .background(RoundedRectangle(cornerRadius: 10)
                            .fill(selectedCoord == coord
                                  ? StudioTheme.hintGoldSoft : StudioTheme.surfaceMuted))
                }
            }

            if revealedHints.contains(clue.id) {
                Label(clue.easyHint, systemImage: "lightbulb.fill")
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(StudioTheme.hintGold)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 14).fill(StudioTheme.hintGoldSoft))
            }

            if showWordBank {
                Text("Which word fits? Tap one:")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.inkPrimary)
                FlowChips(words: clue.wordBank.shuffledDeterministic(seed: clue.id),
                           accent: StudioTheme.crosswordTeal) { word in
                    fillClue(clue, with: word)
                }
            }

            HStack(spacing: 10) {
                SpeakButton(text: clue.clue, tint: StudioTheme.crosswordTeal)
                Button {
                    revealedHints.insert(clue.id)
                    speech.speak(clue.easyHint)
                } label: {
                    Label("Hint", systemImage: "lightbulb")
                }
                .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.hintGold))
                Button {
                    showWordBank.toggle()
                } label: {
                    Label("Word Bank", systemImage: "list.bullet")
                }
                .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.wordLavender))
            }
            HStack(spacing: 10) {
                Button {
                    revealLetter()
                } label: {
                    Label("Show a Letter", systemImage: "eye")
                }
                .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.bookBlue))
                Button {
                    checkPuzzle()
                } label: {
                    Label("Check My Words", systemImage: "checkmark.circle.fill")
                }
                .buttonStyle(StudioPillButtonStyle(background: StudioTheme.successGreen))
            }
        }
        .padding(20)
        .studioCard(accent: StudioTheme.crosswordTeal)
    }

    private var clueList: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("All the clues")
                .font(.system(.headline, design: .rounded).weight(.bold))
                .foregroundStyle(StudioTheme.inkPrimary)
            ForEach(puzzle.clues) { clue in
                Button {
                    select(clue: clue)
                } label: {
                    HStack(spacing: 10) {
                        Text(clue.emoji)
                        Text("\(clue.number) \(clue.direction.label): \(clue.clue)")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(StudioTheme.inkPrimary)
                            .multilineTextAlignment(.leading)
                        Spacer()
                        if isClueCorrect(clue) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(StudioTheme.successGreen)
                        }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 14)
                        .fill(selectedClueID == clue.id
                              ? StudioTheme.crosswordTealSoft : Color.white))
                    .overlay(RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(StudioTheme.crosswordTeal.opacity(
                            selectedClueID == clue.id ? 0.5 : 0.15), lineWidth: 1.2))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(18)
        .studioCard(accent: StudioTheme.crosswordTeal)
    }

    // MARK: Actions

    private func select(clue: CrosswordClue) {
        selectedClueID = clue.id
        showWordBank = false
        let cells = puzzle.clueCells(for: clue)
        selectedCoord = cells.first { (entries[$0.key] ?? "").isEmpty } ?? cells.first
    }

    private func tapCell(_ coord: CrosswordCellCoord) {
        // Tapping the same cell again flips Across/Down when both cross there.
        if selectedCoord == coord, let current = selectedClue {
            let other: ClueDirection = current.direction == .across ? .down : .across
            if let flipped = puzzle.clue(containing: coord, preferring: other),
               flipped.id != current.id {
                selectedClueID = flipped.id
                selectedCoord = coord
                return
            }
        }
        let preferring = selectedClue?.direction ?? .across
        if let clue = puzzle.clue(containing: coord, preferring: preferring) {
            selectedClueID = clue.id
        }
        selectedCoord = coord
    }

    private func typeLetter(_ letter: String) {
        guard let clue = selectedClue, let coord = selectedCoord else { return }
        entries[coord.key] = letter
        wrongKeys.remove(coord.key)
        correctKeys.remove(coord.key)
        let cells = puzzle.clueCells(for: clue)
        if let idx = cells.firstIndex(of: coord) {
            // Move to the next empty cell in this word, else the next cell.
            let rest = Array(cells.dropFirst(idx + 1))
            selectedCoord = rest.first { (entries[$0.key] ?? "").isEmpty } ?? rest.first ?? coord
        }
        checkCompletion()
    }

    private func backspace() {
        guard let clue = selectedClue, let coord = selectedCoord else { return }
        if !(entries[coord.key] ?? "").isEmpty {
            entries[coord.key] = ""
        } else {
            let cells = puzzle.clueCells(for: clue)
            if let idx = cells.firstIndex(of: coord), idx > 0 {
                let prev = cells[idx - 1]
                entries[prev.key] = ""
                selectedCoord = prev
            }
        }
        wrongKeys.remove(coord.key)
        correctKeys.remove(coord.key)
    }

    private func fillClue(_ clue: CrosswordClue, with word: String) {
        let cells = puzzle.clueCells(for: clue)
        for (coord, letter) in zip(cells, Array(word.uppercased())) {
            entries[coord.key] = String(letter)
            wrongKeys.remove(coord.key)
        }
        speech.speak(word.lowercased())
        showWordBank = false
        checkCompletion()
    }

    private func revealLetter() {
        guard let coord = selectedCoord,
              let answer = solution[coord.row][coord.col] else { return }
        entries[coord.key] = String(answer)
        wrongKeys.remove(coord.key)
        if let clue = selectedClue {
            let cells = puzzle.clueCells(for: clue)
            if let idx = cells.firstIndex(of: coord), idx + 1 < cells.count {
                selectedCoord = cells[idx + 1]
            }
        }
        checkCompletion()
    }

    private func isClueCorrect(_ clue: CrosswordClue) -> Bool {
        let cells = puzzle.clueCells(for: clue)
        return zip(cells, Array(clue.answer.uppercased())).allSatisfy { coord, letter in
            entries[coord.key] == String(letter)
        }
    }

    private func checkPuzzle() {
        var wrong: Set<String> = []
        var correct: Set<String> = []
        for row in 0..<puzzle.rows {
            for col in 0..<puzzle.cols {
                guard let answer = solution[row][col] else { continue }
                let key = "\(row),\(col)"
                let entry = entries[key] ?? ""
                if entry == String(answer) {
                    correct.insert(key)
                } else if !entry.isEmpty {
                    wrong.insert(key)
                }
            }
        }
        correctKeys = correct
        wrongKeys = wrong
        if wrong.isEmpty && correct.count == totalCells {
            finishPuzzle()
        } else if wrong.isEmpty {
            speech.speak("Great spelling so far! Keep going.")
            celebration = ("Great spelling! 🌟",
                           "Every letter you wrote is correct. \(totalCells - correct.count) letters to go!",
                           0)
        } else {
            speech.speak("Good try! The pink letters need another look. Use a hint or the word bank.")
            celebration = ("Good try! 💪",
                           "The pink letters need another look. Try a hint or the word bank — you can do it!",
                           0)
        }
    }

    /// Every finished word earns spoken appreciation, a banner, and
    /// a star, then moves her to the next unfinished word.
    private func praiseFinishedWords() {
        for clue in puzzle.clues
        where !praisedClueIDs.contains(clue.id) && isClueCorrect(clue) {
            praisedClueIDs.insert(clue.id)
            appState.addStars(1)
            let message = Self.wordPraises[praiseIndex % Self.wordPraises.count]
            praiseIndex += 1
            praise = "🎉 " + message
            speech.speak(message + " The word is " + clue.answer.lowercased() + "!")
            if let next = puzzle.clues.first(where: { !isClueCorrect($0) }) {
                select(clue: next)
            }
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(2.4))
                praise = nil
            }
            return
        }
    }

    private func checkCompletion() {
        praiseFinishedWords()
        for row in 0..<puzzle.rows {
            for col in 0..<puzzle.cols {
                guard let answer = solution[row][col] else { continue }
                if entries["\(row),\(col)"] != String(answer) { return }
            }
        }
        finishPuzzle()
    }

    private func finishPuzzle() {
        var stars = 0
        if !didAwardStars {
            didAwardStars = true
            if !appState.completedCrosswords.contains(puzzle.id) {
                stars = 5
                appState.addStars(5)
            }
            appState.markCrosswordComplete(puzzle.id)
        }
        correctKeys = Set((0..<puzzle.rows).flatMap { row in
            (0..<puzzle.cols).compactMap { col in
                solution[row][col] == nil ? nil : "\(row),\(col)"
            }
        })
        wrongKeys = []
        speech.speak("YAY! You finished the whole \(puzzle.title) crossword! You are amazing, Shanvi! You can do anything!")
        celebration = ("Puzzle Complete! 🧩🎉",
                       "You found every word in \(puzzle.title). Amazing spelling!",
                       stars)
    }
}

/// Simple wrapping row of word chips.
struct FlowChips: View {
    let words: [String]
    let accent: Color
    let onTap: (String) -> Void

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 10)], spacing: 10) {
            ForEach(words, id: \.self) { word in
                Button {
                    onTap(word)
                } label: {
                    Text(word)
                        .font(.system(.headline, design: .rounded).weight(.bold))
                        .foregroundStyle(accent)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity)
                        .background(Capsule().fill(accent.opacity(0.12)))
                        .overlay(Capsule().strokeBorder(accent.opacity(0.35), lineWidth: 1.2))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

extension Array where Element == String {
    /// Stable shuffle so the word bank order doesn't jump around on redraws,
    /// but the answer isn't always first.
    func shuffledDeterministic(seed: String) -> [String] {
        var result = self
        var state = seed.unicodeScalars.reduce(UInt64(5381)) { ($0 &* 33) &+ UInt64($1.value) }
        func next() -> UInt64 {
            state = state &* 6364136223846793005 &+ 1442695040888963407
            return state >> 33
        }
        if result.count > 1 {
            for i in stride(from: result.count - 1, through: 1, by: -1) {
                let j = Int(next() % UInt64(i + 1))
                result.swapAt(i, j)
            }
        }
        return result
    }
}
