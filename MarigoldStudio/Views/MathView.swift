import PencilKit
import SwiftUI

struct MathView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var speech: SpeechService

    @State private var topic: MathTopic = .additionSubtraction
    @State private var difficulty: MathDifficulty = .gentle
    @State private var problem: MathProblem? = nil
    @State private var input: String = ""
    @State private var hintsShown: Int = 0
    @State private var showVisual: Bool = false
    @State private var attempts: Int = 0
    @State private var solvedCount: Int = 0
    @State private var feedback: Feedback? = nil
    @State private var celebration: String? = nil
    @State private var praise: String? = nil
    @State private var praiseIndex = 0
    @State private var streak = 0
    @State private var scratchCanvas = PKCanvasView()
    @State private var scratchColor: Color = StudioTheme.mathAmber
    @State private var advanceTask: Task<Void, Never>? = nil

    static let mathPraises = [
        "WOW! You are a math superstar, Shanvi!",
        "Yay! Your brain just did a happy dance!",
        "You can do ANYTHING! Amazing!",
        "Brilliant thinking, champion!",
        "Hooray! That answer sparkles!",
        "You are unstoppable at math!",
        "Fantastic! Numbers love you!",
        "Bravo! Super smart solving!",
        "Wow wow wow! Perfect!",
        "You cracked it like a detective!",
        "Magnificent math magic!",
        "Hip hip hooray! Great work!",
        "Your thinking is getting stronger and stronger!",
        "Spectacular! Keep shining!",
        "You did it all by yourself! So proud!",
        "Genius alert! Amazing job!"
    ]

    enum Feedback {
        case correct
        case tryAgain
        case revealed
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                RoomHeader(emoji: "🔢", title: "Math Meadow",
                           subtitle: "Take your time. Hints and pictures will help you, step by step.",
                           accent: StudioTheme.mathAmber)
                topicPicker
                gardenProgress
                if let problem {
                    problemCard(problem)
                }
                scratchPad
            }
            .padding(16)
            .frame(maxWidth: 1100)
            .frame(maxWidth: .infinity)
        }
        .studioPage()
        .navigationTitle("Math Meadow")
        .navigationBarTitleDisplayMode(.inline)
        .studioHomeButton()
        .onAppear {
            if problem == nil { newProblem() }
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
                        LinearGradient(colors: [StudioTheme.mathAmber,
                                                StudioTheme.artCoral],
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
                CelebrationOverlay(title: "You did it! 🔢🎉",
                                   message: celebration,
                                   starsEarned: 2) {
                    self.celebration = nil
                    newProblem()
                }
            }
        }
    }

    private var topicPicker: some View {
        VStack(alignment: .leading, spacing: 14) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(MathTopic.allCases) { item in
                        ChoiceChip(text: item.title, emoji: item.emoji,
                                   accent: StudioTheme.mathAmber,
                                   isSelected: topic == item) {
                            topic = item
                            newProblem()
                        }
                    }
                }
                .padding(.vertical, 2)
            }
            HStack(spacing: 12) {
                Text("Level:")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.inkSecondary)
                ForEach(MathDifficulty.allCases) { level in
                    ChoiceChip(text: level.title,
                               accent: StudioTheme.successGreen,
                               isSelected: difficulty == level) {
                        difficulty = level
                        newProblem()
                    }
                }
                Spacer()
                Text("Solved: \(solvedCount) ⭐  Streak: \(streak) 🔥")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.inkSecondary)
            }
        }
        .padding(18)
        .studioCard(accent: StudioTheme.mathAmber)
    }

    private func problemCard(_ problem: MathProblem) -> some View {
        HStack(alignment: .top, spacing: 24) {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 12) {
                    Text(topic.emoji).font(.system(size: 40))
                    Text(topic.title)
                        .font(.system(.title2, design: .rounded).weight(.bold))
                        .foregroundStyle(StudioTheme.mathAmber)
                    Spacer()
                    SpeakButton(text: problem.spokenPrompt, tint: StudioTheme.mathAmber,
                                label: "Hear the Problem")
                }

                Text(problem.prompt)
                    .font(.system(size: problem.prompt.count > 40 ? 36 : 64,
                                  weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.6)
                    .foregroundStyle(StudioTheme.inkPrimary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 10)

                answerBox(problem)
                feedbackLine(problem)

                if hintsShown > 0 {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(Array(problem.stepHints.prefix(hintsShown).enumerated()), id: \.offset) { index, hint in
                            HStack(alignment: .top, spacing: 10) {
                                Text("\(index + 1)")
                                    .font(.system(.headline, design: .rounded).weight(.bold))
                                    .foregroundStyle(.white)
                                    .frame(width: 30, height: 30)
                                    .background(Circle().fill(StudioTheme.hintGold))
                                Text(hint)
                                    .font(.system(.title3, design: .rounded))
                                    .foregroundStyle(StudioTheme.inkPrimary)
                                Spacer()
                                SpeakButton(text: hint, tint: StudioTheme.hintGold, label: "")
                            }
                        }
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 18).fill(StudioTheme.hintGoldSoft))
                }

                if showVisual {
                    MathVisualAidView(aid: problem.visualAid)
                        .padding(16)
                        .frame(maxWidth: .infinity)
                        .background(RoundedRectangle(cornerRadius: 18).fill(StudioTheme.mathAmberSoft))
                }

                helpButtons(problem)
            }
            .frame(maxWidth: .infinity)

            keypad(problem)
        }
        .padding(24)
        .studioCard(accent: StudioTheme.mathAmber)
    }

    private func answerBox(_ problem: MathProblem) -> some View {
        HStack(spacing: 14) {
            Text("Answer:")
                .font(.system(.title2, design: .rounded).weight(.bold))
                .foregroundStyle(StudioTheme.inkSecondary)
            Text(input.isEmpty ? "?" : input)
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .foregroundStyle(feedback == .correct
                                 ? StudioTheme.successGreen : StudioTheme.inkPrimary)
                .frame(minWidth: 220)
                .padding(.vertical, 10)
                .padding(.horizontal, 20)
                .background(RoundedRectangle(cornerRadius: 18)
                    .fill(feedback == .correct ? StudioTheme.successGreenSoft : StudioTheme.surfaceMuted))
                .overlay(RoundedRectangle(cornerRadius: 18)
                    .strokeBorder(feedback == .correct
                                  ? StudioTheme.successGreen : StudioTheme.borderSoft,
                                  lineWidth: feedback == .correct ? 3 : 1.2))
            if feedback == .correct {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(StudioTheme.successGreen)
            }
            Spacer()
        }
    }

    @ViewBuilder
    private func feedbackLine(_ problem: MathProblem) -> some View {
        switch feedback {
        case .correct:
            Text("Correct! \(problem.prompt.replacingOccurrences(of: "?", with: problem.correctAnswerDisplay)) 🎉")
                .font(.system(.title3, design: .rounded).weight(.bold))
                .foregroundStyle(StudioTheme.successGreen)
        case .tryAgain:
            Text("Good try! Look at a hint or the picture help, then try again. You can do it! 💪")
                .font(.system(.title3, design: .rounded).weight(.semibold))
                .foregroundStyle(StudioTheme.artCoral)
        case .revealed:
            Text("The answer is \(problem.correctAnswerDisplay). Read the steps, then try the next one!")
                .font(.system(.title3, design: .rounded).weight(.semibold))
                .foregroundStyle(StudioTheme.bookBlue)
        case nil:
            EmptyView()
        }
    }

    private func helpButtons(_ problem: MathProblem) -> some View {
        HStack(spacing: 12) {
            Button {
                if hintsShown < problem.stepHints.count {
                    hintsShown += 1
                    speech.speak(problem.stepHints[hintsShown - 1])
                }
            } label: {
                Label(hintsShown == 0 ? "Show a Hint" : "Next Step",
                      systemImage: "lightbulb.fill")
            }
            .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.hintGold))
            .disabled(hintsShown >= problem.stepHints.count)
            .opacity(hintsShown >= problem.stepHints.count ? 0.45 : 1)

            Button {
                showVisual.toggle()
            } label: {
                Label(showVisual ? "Hide Picture Help" : "Picture Help",
                      systemImage: "photo.fill")
            }
            .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.patternMint))

            if attempts >= 2 && feedback != .correct && feedback != .revealed {
                Button {
                    feedback = .revealed
                    hintsShown = problem.stepHints.count
                    showVisual = true
                    speech.speak("The answer is \(problem.correctAnswerDisplay). \(problem.stepHints.last ?? "")")
                } label: {
                    Label("Show Me the Answer", systemImage: "eye.fill")
                }
                .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.bookBlue))
            }

            Spacer()

            Button {
                newProblem()
            } label: {
                Label("Next Problem", systemImage: "arrow.right.circle.fill")
            }
            .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.artCoral))
        }
    }

    private func keypad(_ problem: MathProblem) -> some View {
        VStack(spacing: 10) {
            ForEach([["7", "8", "9"], ["4", "5", "6"], ["1", "2", "3"]], id: \.self) { row in
                HStack(spacing: 10) {
                    ForEach(row, id: \.self) { key in
                        keyButton(key) { append(key) }
                    }
                }
            }
            HStack(spacing: 10) {
                if problem.inputMode == .fraction {
                    keyButton("/") { append("/") }
                } else if problem.inputMode == .decimal {
                    keyButton(".") { append(".") }
                } else {
                    keyButton("−") { append("-") }
                }
                keyButton("0") { append("0") }
                Button {
                    if !input.isEmpty { input.removeLast() }
                    if feedback == .tryAgain { feedback = nil }
                } label: {
                    Image(systemName: "delete.left.fill")
                        .font(.system(.title2))
                        .foregroundStyle(StudioTheme.artCoral)
                        .frame(width: 84, height: 72)
                        .background(RoundedRectangle(cornerRadius: 16).fill(StudioTheme.artCoralSoft))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Delete")
            }
            Button {
                checkAnswer(problem)
            } label: {
                Label("Check Answer", systemImage: "checkmark.circle.fill")
                    .frame(width: 252)
            }
            .buttonStyle(StudioPillButtonStyle(background: StudioTheme.successGreen,
                                              horizontalPadding: 10, verticalPadding: 16))
            .disabled(input.isEmpty || feedback == .correct)
            .opacity(input.isEmpty || feedback == .correct ? 0.45 : 1)
        }
    }

    private func keyButton(_ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(StudioTheme.inkPrimary)
                .frame(width: 84, height: 72)
                .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
                .overlay(RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(StudioTheme.borderSoft, lineWidth: 1.2))
        }
        .buttonStyle(.plain)
    }

    /// A flower grows for every problem solved. Pure delight,
    /// nothing to lose.
    private var gardenProgress: some View {
        HStack(spacing: 8) {
            Text("🌱")
            ForEach(0..<10, id: \.self) { i in
                Text(i < solvedCount % 10 || (solvedCount > 0 && solvedCount % 10 == 0)
                     ? ["🌷", "🌻", "🌸", "🌼", "🌺"][i % 5] : "·")
                    .font(.system(size: 30))
                    .opacity(i < solvedCount % 10 || (solvedCount > 0 && solvedCount % 10 == 0) ? 1 : 0.25)
            }
            Spacer()
            Text(streak >= 3 ? "🔥 \(streak) in a row! On fire!" : "Solve problems to grow your garden!")
                .font(.system(.headline, design: .rounded).weight(.semibold))
                .foregroundStyle(StudioTheme.mathAmber)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .studioCard(accent: StudioTheme.successGreen)
    }

    /// Scratch paper for working out: draw, count, cross out.
    /// Clears itself for each new problem.
    private var scratchPad: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Text("✏️ Scratch Paper")
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .foregroundStyle(StudioTheme.mathAmber)
                Text("Draw, count, and work it out here!")
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(StudioTheme.inkSecondary)
                Spacer()
                ForEach([StudioTheme.mathAmber, StudioTheme.artCoral,
                         StudioTheme.bookBlue, StudioTheme.successGreen],
                        id: \.self) { color in
                    Button {
                        scratchColor = color
                    } label: {
                        Circle().fill(color)
                            .frame(width: 38, height: 38)
                            .overlay(Circle().strokeBorder(
                                scratchColor == color ? StudioTheme.inkPrimary : .clear,
                                lineWidth: 3))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Scratch pen color")
                }
                Button {
                    scratchCanvas.drawing = PKDrawing()
                } label: {
                    Label("Clear", systemImage: "eraser.fill")
                }
                .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.bookBlue))
            }
            ZStack {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.white)
                // graph paper grid
                Canvas { context, size in
                    var path = Path()
                    let step: CGFloat = 36
                    var x: CGFloat = step
                    while x < size.width {
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x, y: size.height))
                        x += step
                    }
                    var y: CGFloat = step
                    while y < size.height {
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: size.width, y: y))
                        y += step
                    }
                    context.stroke(path,
                                   with: .color(StudioTheme.bookBlue.opacity(0.14)),
                                   lineWidth: 1)
                }
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                PaintingCanvas(
                    canvasView: $scratchCanvas,
                    tool: PKInkingTool(.pencil, color: UIColor(scratchColor), width: 6),
                    zoomable: false
                )
            }
            .frame(height: 300)
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(StudioTheme.mathAmber.opacity(0.35), lineWidth: 2)
            )
        }
        .padding(18)
        .studioCard(accent: StudioTheme.mathAmber)
    }

    private func append(_ key: String) {
        guard feedback != .correct else { return }
        if key == "-" && !input.isEmpty { return }
        if (key == "." || key == "/") && input.contains(key) { return }
        guard input.count < 12 else { return }
        input += key
        if feedback == .tryAgain { feedback = nil }
    }

    private func checkAnswer(_ problem: MathProblem) {
        if problem.isCorrect(input: input) {
            feedback = .correct
            solvedCount += 1
            streak += 1
            appState.addStars(2)
            let message = Self.mathPraises[praiseIndex % Self.mathPraises.count]
            praiseIndex += 1
            praise = "🎉 " + message
            speech.speak(message + " The answer is " + problem.correctAnswerDisplay + "!")
            if solvedCount % 5 == 0 {
                celebration = "You solved \(solvedCount) problems and grew a whole flower garden! \(problem.prompt.replacingOccurrences(of: "?", with: problem.correctAnswerDisplay))"
            } else {
                advanceTask?.cancel()
                advanceTask = Task { @MainActor in
                    try? await Task.sleep(for: .seconds(2.8))
                    guard !Task.isCancelled else { return }
                    praise = nil
                    newProblem()
                }
            }
        } else {
            attempts += 1
            feedback = .tryAgain
            if hintsShown == 0 {
                hintsShown = 1
            }
            speech.speak("Good try! Here is a hint. \(problem.stepHints[min(hintsShown, problem.stepHints.count) - 1])")
        }
    }

    private func newProblem() {
        advanceTask?.cancel()
        praise = nil
        scratchCanvas.drawing = PKDrawing()
        problem = MathGenerator.generate(topic: topic, difficulty: difficulty)
        input = ""
        hintsShown = 0
        showVisual = false
        attempts = 0
        feedback = nil
    }
}

// MARK: - Picture help for each kind of problem

struct MathVisualAidView: View {
    let aid: MathVisualAid

    var body: some View {
        switch aid {
        case .placeValue(let a, let b, let isAddition):
            VStack(alignment: .leading, spacing: 12) {
                Text(isAddition ? "Break the numbers into tens and ones, then add."
                                : "Break the numbers into tens and ones, then subtract.")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.inkPrimary)
                placeValueRow(a)
                Text(isAddition ? "plus" : "minus")
                    .font(.system(.headline, design: .rounded).weight(.bold))
                    .foregroundStyle(StudioTheme.mathAmber)
                placeValueRow(b)
            }
        case .partialProducts(let tens, let ones, let multiplier):
            VStack(alignment: .leading, spacing: 10) {
                Text("Split it into two easy multiplications:")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.inkPrimary)
                Text("\(tens) × \(multiplier) = \(tens * multiplier)")
                    .font(.system(.title2, design: .rounded).weight(.bold))
                Text("\(ones) × \(multiplier) = \(ones * multiplier)")
                    .font(.system(.title2, design: .rounded).weight(.bold))
                Text("Then add: \(tens * multiplier) + \(ones * multiplier) = ?")
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .foregroundStyle(StudioTheme.mathAmber)
            }
            .foregroundStyle(StudioTheme.inkPrimary)
        case .equalGroups(let total, let groups, let perGroup):
            VStack(alignment: .leading, spacing: 12) {
                Text("\(total) shared into \(groups) equal groups. Count the dots in one group:")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.inkPrimary)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 130), spacing: 14)], spacing: 14) {
                    ForEach(0..<groups, id: \.self) { _ in
                        HStack(spacing: 5) {
                            ForEach(0..<perGroup, id: \.self) { _ in
                                Circle()
                                    .fill(StudioTheme.mathAmber)
                                    .frame(width: 16, height: 16)
                            }
                        }
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Color.white))
                        .overlay(RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(StudioTheme.mathAmber.opacity(0.4), lineWidth: 1.2))
                    }
                }
            }
        case .fractionBars(let numA, let numB, let denom, let isAddition):
            VStack(alignment: .leading, spacing: 12) {
                Text("The bars are cut into \(denom) equal pieces. Count the colored pieces.")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.inkPrimary)
                fractionBar(numerator: numA, denominator: denom, color: StudioTheme.mathAmber)
                Text(isAddition ? "plus" : "minus")
                    .font(.system(.headline, design: .rounded).weight(.bold))
                    .foregroundStyle(StudioTheme.mathAmber)
                fractionBar(numerator: numB, denominator: denom, color: StudioTheme.crosswordTeal)
            }
        case .moneyBreakdown(let dollarsA, let centsA, let dollarsB, let centsB, let isAddition):
            VStack(alignment: .leading, spacing: 10) {
                Text("Work with dollars and cents separately:")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.inkPrimary)
                Text("$\(dollarsA).\(String(format: "%02d", centsA))  =  \(dollarsA) dollars and \(centsA) cents")
                    .font(.system(.title3, design: .rounded).weight(.semibold))
                Text("\(isAddition ? "+" : "−")  $\(dollarsB).\(String(format: "%02d", centsB))  =  \(dollarsB) dollars and \(centsB) cents")
                    .font(.system(.title3, design: .rounded).weight(.semibold))
                Text("Tip: 100 cents makes 1 dollar.")
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(StudioTheme.mathAmber)
            }
            .foregroundStyle(StudioTheme.inkPrimary)
        case .patternJumps(let terms, let step, let isMultiply):
            VStack(alignment: .leading, spacing: 12) {
                Text(isMultiply ? "Each number is multiplied by \(step)."
                                : "Each number jumps by \(step > 0 ? "+\(step)" : "\(step)").")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.inkPrimary)
                HStack(spacing: 8) {
                    ForEach(Array(terms.enumerated()), id: \.offset) { index, term in
                        Text("\(term)")
                            .font(.system(.title2, design: .rounded).weight(.bold))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(RoundedRectangle(cornerRadius: 14).fill(Color.white))
                        if index < terms.count - 1 {
                            VStack(spacing: 2) {
                                Text(isMultiply ? "×\(step)" : (step > 0 ? "+\(step)" : "\(step)"))
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                    .foregroundStyle(StudioTheme.mathAmber)
                                Image(systemName: "arrow.right")
                                    .foregroundStyle(StudioTheme.mathAmber)
                            }
                        }
                    }
                    Image(systemName: "arrow.right")
                        .foregroundStyle(StudioTheme.mathAmber)
                    Text("?")
                        .font(.system(.title2, design: .rounded).weight(.bold))
                        .foregroundStyle(StudioTheme.mathAmber)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 14).fill(StudioTheme.hintGoldSoft))
                }
            }
        case .clockFace(let hour, let minute):
            VStack(spacing: 12) {
                Text("Short hand = hour (\(hour)). Long hand = minutes (\(minute)).")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.inkPrimary)
                ClockFaceView(hour: hour, minute: minute)
                    .frame(width: 230, height: 230)
            }
            .frame(maxWidth: .infinity)
        case .shapeSides(let name, let sides, let count):
            VStack(spacing: 12) {
                Text(count == 1
                     ? "Count the sides of the \(name):"
                     : "Each \(name) has \(sides) sides. There are \(count) of them:")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.inkPrimary)
                HStack(spacing: 18) {
                    ForEach(0..<count, id: \.self) { _ in
                        PolygonShape(sides: sides)
                            .stroke(StudioTheme.mathAmber, lineWidth: 4)
                            .frame(width: 92, height: 92)
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func placeValueRow(_ value: Int) -> some View {
        let hundreds = value / 100
        let tens = (value % 100) / 10
        let ones = value % 10
        return HStack(spacing: 16) {
            Text("\(value)")
                .font(.system(.title2, design: .rounded).weight(.bold))
                .frame(width: 76, alignment: .trailing)
            if hundreds > 0 {
                labeledBlocks(count: hundreds, label: "hundreds", color: StudioTheme.wordLavender)
            }
            labeledBlocks(count: tens, label: "tens", color: StudioTheme.crosswordTeal)
            labeledBlocks(count: ones, label: "ones", color: StudioTheme.mathAmber)
        }
        .foregroundStyle(StudioTheme.inkPrimary)
    }

    private func labeledBlocks(count: Int, label: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 3) {
                ForEach(0..<max(count, 1), id: \.self) { i in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(count == 0 ? StudioTheme.borderSoft : color)
                        .frame(width: 14, height: 26)
                        .opacity(count == 0 && i > 0 ? 0 : 1)
                }
            }
            Text("\(count) \(label)")
                .font(.system(.caption, design: .rounded).weight(.semibold))
                .foregroundStyle(StudioTheme.inkSecondary)
        }
    }

    private func fractionBar(numerator: Int, denominator: Int, color: Color) -> some View {
        HStack(spacing: 4) {
            ForEach(0..<denominator, id: \.self) { i in
                RoundedRectangle(cornerRadius: 8)
                    .fill(i < numerator ? color : Color.white)
                    .frame(height: 44)
                    .overlay(RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(color.opacity(0.55), lineWidth: 1.5))
            }
            Text("\(numerator)/\(denominator)")
                .font(.system(.title3, design: .rounded).weight(.bold))
                .foregroundStyle(StudioTheme.inkPrimary)
                .frame(width: 70)
        }
    }
}


/// A friendly analog clock face for Telling Time picture help.
struct ClockFaceView: View {
    let hour: Int
    let minute: Int

    var body: some View {
        GeometryReader { geo in
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let radius = min(geo.size.width, geo.size.height) / 2
            ZStack {
                Circle()
                    .fill(Color.white)
                Circle()
                    .strokeBorder(StudioTheme.mathAmber, lineWidth: 5)
                ForEach(1...12, id: \.self) { number in
                    let angle = Double(number) / 12 * 2 * .pi - .pi / 2
                    Text("\(number)")
                        .font(.system(size: radius * 0.19, weight: .bold, design: .rounded))
                        .foregroundStyle(StudioTheme.inkPrimary)
                        .position(x: center.x + cos(angle) * radius * 0.8,
                                  y: center.y + sin(angle) * radius * 0.8)
                }
                // Minute hand (long)
                hand(angle: Double(minute) / 60 * 2 * .pi - .pi / 2,
                     length: radius * 0.68, width: 5,
                     color: StudioTheme.crosswordTeal, center: center)
                // Hour hand (short)
                hand(angle: (Double(hour % 12) + Double(minute) / 60) / 12 * 2 * .pi - .pi / 2,
                     length: radius * 0.46, width: 8,
                     color: StudioTheme.artCoral, center: center)
                Circle()
                    .fill(StudioTheme.inkPrimary)
                    .frame(width: 14, height: 14)
                    .position(center)
            }
        }
    }

    private func hand(angle: Double, length: CGFloat, width: CGFloat,
                      color: Color, center: CGPoint) -> some View {
        Path { path in
            path.move(to: center)
            path.addLine(to: CGPoint(x: center.x + cos(angle) * length,
                                     y: center.y + sin(angle) * length))
        }
        .stroke(color, style: StrokeStyle(lineWidth: width, lineCap: .round))
    }
}

/// Regular polygon outline used by Shapes picture help.
struct PolygonShape: Shape {
    let sides: Int

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        for i in 0..<sides {
            let angle = Double(i) / Double(sides) * 2 * .pi - .pi / 2
            let point = CGPoint(x: center.x + cos(angle) * radius,
                                y: center.y + sin(angle) * radius)
            if i == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        path.closeSubpath()
        return path
    }
}
