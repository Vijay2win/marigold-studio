import Foundation

enum MathTopic: String, CaseIterable, Identifiable {
    case additionSubtraction
    case multiplication
    case division
    case fractions
    case decimalsMoney
    case numberPatterns

    var id: String { rawValue }

    var title: String {
        switch self {
        case .additionSubtraction: return "Add & Subtract"
        case .multiplication: return "Multiply"
        case .division: return "Divide"
        case .fractions: return "Fractions"
        case .decimalsMoney: return "Decimals & Money"
        case .numberPatterns: return "Number Patterns"
        }
    }

    var shortTitle: String {
        switch self {
        case .additionSubtraction: return "Add/Sub"
        case .multiplication: return "Multiply"
        case .division: return "Divide"
        case .fractions: return "Fractions"
        case .decimalsMoney: return "Money"
        case .numberPatterns: return "Patterns"
        }
    }

    var emoji: String {
        switch self {
        case .additionSubtraction: return "➕"
        case .multiplication: return "✖️"
        case .division: return "➗"
        case .fractions: return "🥧"
        case .decimalsMoney: return "💵"
        case .numberPatterns: return "🔢"
        }
    }

    var inputMode: MathInputMode {
        switch self {
        case .fractions: return .fraction
        case .decimalsMoney: return .decimal
        default: return .integer
        }
    }
}

enum MathDifficulty: String, CaseIterable, Identifiable {
    case gentle
    case grade5

    var id: String { rawValue }

    var title: String {
        switch self {
        case .gentle: return "Warm-Up"
        case .grade5: return "5th Grade"
        }
    }
}

enum MathInputMode: Equatable {
    case integer
    case fraction
    case decimal
}

enum MathVisualAid: Equatable {
    case placeValue(a: Int, b: Int, isAddition: Bool)
    case partialProducts(tens: Int, ones: Int, multiplier: Int)
    case equalGroups(total: Int, groups: Int, perGroup: Int)
    case fractionBars(numA: Int, numB: Int, denom: Int, isAddition: Bool)
    case moneyBreakdown(dollarsA: Int, centsA: Int, dollarsB: Int, centsB: Int, isAddition: Bool)
    case patternJumps(terms: [Int], step: Int, isMultiply: Bool)
}

struct MathProblem: Identifiable, Equatable {
    let id: UUID
    let topic: MathTopic
    let difficulty: MathDifficulty
    let prompt: String
    let spokenPrompt: String
    let correctAnswerDisplay: String
    let acceptedAnswers: [String]
    let stepHints: [String]
    let visualAid: MathVisualAid
    let inputMode: MathInputMode

    func isCorrect(input: String) -> Bool {
        let normalized = Self.normalize(input)
        guard !normalized.isEmpty else { return false }
        return acceptedAnswers.contains { Self.normalize($0) == normalized }
    }

    static func normalize(_ raw: String) -> String {
        var s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: " ", with: "")
        // Normalize trailing ".00" or ".0" for whole-number decimals if someone types them
        if s.contains("."), !s.contains("/") {
            if let value = Double(s) {
                if value == floor(value) {
                    s = String(Int(value))
                } else {
                    s = String(format: "%.2f", value)
                    while s.hasSuffix("0") { s.removeLast() }
                }
            }
        }
        return s
    }
}

enum MathGenerator {
    static func generate(topic: MathTopic, difficulty: MathDifficulty) -> MathProblem {
        switch topic {
        case .additionSubtraction:
            return makeAdditionSubtraction(difficulty: difficulty)
        case .multiplication:
            return makeMultiplication(difficulty: difficulty)
        case .division:
            return makeDivision(difficulty: difficulty)
        case .fractions:
            return makeFractions(difficulty: difficulty)
        case .decimalsMoney:
            return makeDecimalsMoney(difficulty: difficulty)
        case .numberPatterns:
            return makeNumberPatterns(difficulty: difficulty)
        }
    }

    private static func makeAdditionSubtraction(difficulty: MathDifficulty) -> MathProblem {
        let isAddition = Bool.random()
        if difficulty == .gentle {
            if isAddition {
                let a = Int.random(in: 24...89)
                let b = Int.random(in: 15...48)
                let ans = a + b
                return MathProblem(
                    id: UUID(),
                    topic: .additionSubtraction,
                    difficulty: difficulty,
                    prompt: "\(a) + \(b) = ?",
                    spokenPrompt: "What is \(a) plus \(b)?",
                    correctAnswerDisplay: "\(ans)",
                    acceptedAnswers: ["\(ans)"],
                    stepHints: [
                        "Break apart the tens and ones: \(a) is \((a / 10) * 10) + \(a % 10), and \(b) is \((b / 10) * 10) + \(b % 10).",
                        "Add the tens: \((a / 10) * 10) + \((b / 10) * 10) = \(((a / 10) + (b / 10)) * 10). Add the ones: \(a % 10) + \(b % 10) = \((a % 10) + (b % 10)).",
                        "Put them together: \(((a / 10) + (b / 10)) * 10) + \((a % 10) + (b % 10)) = \(ans)."
                    ],
                    visualAid: .placeValue(a: a, b: b, isAddition: true),
                    inputMode: .integer
                )
            } else {
                let b = Int.random(in: 12...45)
                let ans = Int.random(in: 18...65)
                let a = ans + b
                return MathProblem(
                    id: UUID(),
                    topic: .additionSubtraction,
                    difficulty: difficulty,
                    prompt: "\(a) − \(b) = ?",
                    spokenPrompt: "What is \(a) minus \(b)?",
                    correctAnswerDisplay: "\(ans)",
                    acceptedAnswers: ["\(ans)"],
                    stepHints: [
                        "Start at \(a) and take away the tens of \(b) first: \(a) − \((b / 10) * 10) = \(a - (b / 10) * 10).",
                        "Now take away the ones of \(b): \(a - (b / 10) * 10) − \(b % 10).",
                        "That gives you \(ans)! Check: \(ans) + \(b) = \(a)."
                    ],
                    visualAid: .placeValue(a: a, b: b, isAddition: false),
                    inputMode: .integer
                )
            }
        } else {
            if isAddition {
                let a = Int.random(in: 145...589)
                let b = Int.random(in: 126...388)
                let ans = a + b
                let onesSum = (a % 10) + (b % 10)
                let tensSum = ((a / 10) % 10) * 10 + ((b / 10) % 10) * 10
                let hundredsSum = (a / 100) * 100 + (b / 100) * 100
                return MathProblem(
                    id: UUID(),
                    topic: .additionSubtraction,
                    difficulty: difficulty,
                    prompt: "\(a) + \(b) = ?",
                    spokenPrompt: "What is \(a) plus \(b)?",
                    correctAnswerDisplay: "\(ans)",
                    acceptedAnswers: ["\(ans)"],
                    stepHints: [
                        "Add the hundreds: \(hundredsSum). Add the tens: \(tensSum).",
                        "Add the ones: \(a % 10) + \(b % 10) = \(onesSum).",
                        "Combine them all: \(hundredsSum) + \(tensSum) + \(onesSum) = \(ans)."
                    ],
                    visualAid: .placeValue(a: a, b: b, isAddition: true),
                    inputMode: .integer
                )
            } else {
                let b = Int.random(in: 118...349)
                let ans = Int.random(in: 124...480)
                let a = ans + b
                let step1 = a - (b / 100) * 100
                let step2 = step1 - ((b / 10) % 10) * 10
                return MathProblem(
                    id: UUID(),
                    topic: .additionSubtraction,
                    difficulty: difficulty,
                    prompt: "\(a) − \(b) = ?",
                    spokenPrompt: "What is \(a) minus \(b)?",
                    correctAnswerDisplay: "\(ans)",
                    acceptedAnswers: ["\(ans)"],
                    stepHints: [
                        "Subtract the hundreds first: \(a) − \((b / 100) * 100) = \(step1).",
                        "Next subtract the tens: \(step1) − \(((b / 10) % 10) * 10) = \(step2).",
                        "Finally subtract the ones: \(step2) − \(b % 10) = \(ans)."
                    ],
                    visualAid: .placeValue(a: a, b: b, isAddition: false),
                    inputMode: .integer
                )
            }
        }
    }

    private static func makeMultiplication(difficulty: MathDifficulty) -> MathProblem {
        if difficulty == .gentle {
            let a = Int.random(in: 3...9)
            let b = Int.random(in: 4...9)
            let ans = a * b
            let tens = 0
            return MathProblem(
                id: UUID(),
                topic: .multiplication,
                difficulty: difficulty,
                prompt: "\(a) × \(b) = ?",
                spokenPrompt: "What is \(a) times \(b)?",
                correctAnswerDisplay: "\(ans)",
                acceptedAnswers: ["\(ans)"],
                stepHints: [
                    "Think of \(a) equal groups of \(b).",
                    "Try skip-counting by \(b): \( (1...a).map { String($0 * b) }.joined(separator: ", ") ).",
                    "The total is \(ans)."
                ],
                visualAid: .partialProducts(tens: tens, ones: a, multiplier: b),
                inputMode: .integer
            )
        } else {
            let twoDigit = Int.random(in: 12...36)
            let mult = Int.random(in: 3...8)
            let tens = (twoDigit / 10) * 10
            let ones = twoDigit % 10
            let partA = tens * mult
            let partB = ones * mult
            let ans = twoDigit * mult
            return MathProblem(
                id: UUID(),
                topic: .multiplication,
                difficulty: difficulty,
                prompt: "\(twoDigit) × \(mult) = ?",
                spokenPrompt: "What is \(twoDigit) times \(mult)?",
                correctAnswerDisplay: "\(ans)",
                acceptedAnswers: ["\(ans)"],
                stepHints: [
                    "Split \(twoDigit) into \(tens) + \(ones).",
                    "Multiply each part by \(mult): \(tens) × \(mult) = \(partA), and \(ones) × \(mult) = \(partB).",
                    "Add the two parts together: \(partA) + \(partB) = \(ans)."
                ],
                visualAid: .partialProducts(tens: tens, ones: ones, multiplier: mult),
                inputMode: .integer
            )
        }
    }

    private static func makeDivision(difficulty: MathDifficulty) -> MathProblem {
        let groups = difficulty == .gentle ? Int.random(in: 2...6) : Int.random(in: 3...9)
        let perGroup = difficulty == .gentle ? Int.random(in: 3...8) : Int.random(in: 4...12)
        let total = groups * perGroup
        return MathProblem(
            id: UUID(),
            topic: .division,
            difficulty: difficulty,
            prompt: "\(total) ÷ \(groups) = ?",
            spokenPrompt: "What is \(total) divided by \(groups)?",
            correctAnswerDisplay: "\(perGroup)",
            acceptedAnswers: ["\(perGroup)"],
            stepHints: [
                "Think: if we share \(total) equally into \(groups) groups, how many go in each group?",
                "Use multiplication backwards: \(groups) × ? = \(total).",
                "Since \(groups) × \(perGroup) = \(total), the answer is \(perGroup)."
            ],
            visualAid: .equalGroups(total: total, groups: groups, perGroup: perGroup),
            inputMode: .integer
        )
    }

    private static func makeFractions(difficulty: MathDifficulty) -> MathProblem {
        let denominators = difficulty == .gentle ? [4, 5, 6, 8] : [6, 8, 10, 12]
        let denom = denominators.randomElement() ?? 8
        let isAddition = Bool.random()

        let numA: Int
        let numB: Int
        let resultNum: Int

        if isAddition {
            numA = Int.random(in: 1...(denom - 2))
            numB = Int.random(in: 1...(denom - numA))
            resultNum = numA + numB
        } else {
            numA = Int.random(in: 2...(denom - 1))
            numB = Int.random(in: 1...(numA - 1))
            resultNum = numA - numB
        }

        let opSymbol = isAddition ? "+" : "−"
        let opWord = isAddition ? "plus" : "minus"
        let rawFrac = "\(resultNum)/\(denom)"
        let g = gcd(resultNum, denom)
        let simpNum = resultNum / g
        let simpDenom = denom / g
        let simpFrac = simpDenom == 1 ? "\(simpNum)" : "\(simpNum)/\(simpDenom)"

        var accepted = [rawFrac, simpFrac]
        if simpDenom == 1 {
            accepted.append("\(simpNum)/1")
        }
        accepted = Array(Set(accepted))

        return MathProblem(
            id: UUID(),
            topic: .fractions,
            difficulty: difficulty,
            prompt: "\(numA)/\(denom) \(opSymbol) \(numB)/\(denom) = ?",
            spokenPrompt: "What is \(numA) over \(denom) \(opWord) \(numB) over \(denom)?",
            correctAnswerDisplay: rawFrac,
            acceptedAnswers: accepted,
            stepHints: [
                "Both fractions have the same bottom number (\(denom)), so the denominator stays \(denom).",
                "Only \(isAddition ? "add" : "subtract") the top numbers: \(numA) \(opSymbol) \(numB) = \(resultNum).",
                "Put \(resultNum) over \(denom): \(rawFrac)\(simpFrac != rawFrac ? " (also equals \(simpFrac))" : "")."
            ],
            visualAid: .fractionBars(numA: numA, numB: numB, denom: denom, isAddition: isAddition),
            inputMode: .fraction
        )
    }

    private static func makeDecimalsMoney(difficulty: MathDifficulty) -> MathProblem {
        let isAddition = Bool.random()
        let centOptions = difficulty == .gentle ? [25, 50, 75] : [15, 25, 35, 45, 50, 65, 75, 85]

        var dA = Int.random(in: 2...8)
        var cA = centOptions.randomElement() ?? 50
        var dB = Int.random(in: 1...5)
        var cB = centOptions.randomElement() ?? 25

        let totalA = dA * 100 + cA
        let totalB = dB * 100 + cB
        if !isAddition && totalB >= totalA {
            swap(&dA, &dB)
            swap(&cA, &cB)
        }
        let finalA = dA * 100 + cA
        let finalB = dB * 100 + cB
        let adjA = (!isAddition && finalA == finalB) ? finalA + 100 : finalA
        let finalResult = isAddition ? (adjA + finalB) : (adjA - finalB)

        let displayA = formatMoney(adjA)
        let displayB = formatMoney(finalB)
        let displayRes = formatMoney(finalResult)
        let opSymbol = isAddition ? "+" : "−"
        let opWord = isAddition ? "plus" : "minus"

        let adjDollarsA = adjA / 100
        let adjCentsA = adjA % 100
        let dollarsB = finalB / 100
        let centsB = finalB % 100

        let hint1 = "Line up the decimal points: $\(displayA) and $\(displayB)."
        let hint2 = isAddition
            ? "Add the dollars ($\(adjDollarsA) + $\(dollarsB) = $\(adjDollarsA + dollarsB)) and add the cents (\(adjCentsA)¢ + \(centsB)¢ = \(adjCentsA + centsB)¢)."
            : "Count up or subtract cents first, then subtract the dollars."
        let hint3 = "The total is $\(displayRes). You can type \(displayRes)."

        return MathProblem(
            id: UUID(),
            topic: .decimalsMoney,
            difficulty: difficulty,
            prompt: "$\(displayA) \(opSymbol) $\(displayB) = ?",
            spokenPrompt: "What is \(displayA) dollars \(opWord) \(displayB) dollars?",
            correctAnswerDisplay: displayRes,
            acceptedAnswers: [displayRes, "$\(displayRes)"],
            stepHints: [hint1, hint2, hint3],
            visualAid: .moneyBreakdown(
                dollarsA: adjDollarsA,
                centsA: adjCentsA,
                dollarsB: dollarsB,
                centsB: centsB,
                isAddition: isAddition
            ),
            inputMode: .decimal
        )
    }

    private static func makeNumberPatterns(difficulty: MathDifficulty) -> MathProblem {
        let isMultiply = (difficulty == .grade5) && (Int.random(in: 0...3) == 0)
        if isMultiply {
            let start = Int.random(in: 2...5)
            let ratio = 2
            let terms = (0..<4).map { start * Int(pow(Double(ratio), Double($0))) }
            let answer = start * Int(pow(Double(ratio), 4.0))
            return MathProblem(
                id: UUID(),
                topic: .numberPatterns,
                difficulty: difficulty,
                prompt: "\(terms.map(String.init).joined(separator: ", ")), ?",
                spokenPrompt: "Find the next number in the pattern: \(terms.map(String.init).joined(separator: ", ")).",
                correctAnswerDisplay: "\(answer)",
                acceptedAnswers: ["\(answer)"],
                stepHints: [
                    "Look at how each number grows to the next one.",
                    "Every step multiplies by \(ratio) (doubles!): \(terms[0]) × 2 = \(terms[1]).",
                    "Double the last number: \(terms[3]) × 2 = \(answer)."
                ],
                visualAid: .patternJumps(terms: terms, step: ratio, isMultiply: true),
                inputMode: .integer
            )
        } else {
            let steps = difficulty == .gentle ? [2, 3, 4, 5, 10] : [6, 7, 8, 9, 11, 12, 15]
            let step = steps.randomElement() ?? 5
            let start = difficulty == .gentle ? Int.random(in: 2...20) : Int.random(in: 5...40)
            let terms = (0..<4).map { start + $0 * step }
            let answer = start + 4 * step
            return MathProblem(
                id: UUID(),
                topic: .numberPatterns,
                difficulty: difficulty,
                prompt: "\(terms.map(String.init).joined(separator: ", ")), ?",
                spokenPrompt: "Find the next number in the pattern: \(terms.map(String.init).joined(separator: ", ")).",
                correctAnswerDisplay: "\(answer)",
                acceptedAnswers: ["\(answer)"],
                stepHints: [
                    "Find the jump between the first two numbers: \(terms[1]) − \(terms[0]) = \(step).",
                    "Each jump adds +\(step) every single time.",
                    "Add \(step) to the last number: \(terms[3]) + \(step) = \(answer)."
                ],
                visualAid: .patternJumps(terms: terms, step: step, isMultiply: false),
                inputMode: .integer
            )
        }
    }

    private static func formatMoney(_ cents: Int) -> String {
        let d = cents / 100
        let c = cents % 100
        return String(format: "%d.%02d", d, c)
    }

    private static func gcd(_ a: Int, _ b: Int) -> Int {
        var x = abs(a)
        var y = abs(b)
        while y != 0 {
            let temp = y
            y = x % y
            x = temp
        }
        return max(1, x)
    }
}
