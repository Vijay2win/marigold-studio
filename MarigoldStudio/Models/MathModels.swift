import Foundation

enum MathTopic: String, CaseIterable, Identifiable {
    case additionSubtraction
    case multiplication
    case division
    case fractions
    case decimalsMoney
    case numberPatterns
    case wordProblems
    case tellingTime
    case shapes

    var id: String { rawValue }

    var title: String {
        switch self {
        case .additionSubtraction: return "Add & Subtract"
        case .multiplication: return "Multiply"
        case .division: return "Divide"
        case .fractions: return "Fractions"
        case .decimalsMoney: return "Decimals & Money"
        case .numberPatterns: return "Number Patterns"
        case .wordProblems: return "Story Problems"
        case .tellingTime: return "Telling Time"
        case .shapes: return "Shapes"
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
        case .wordProblems: return "Stories"
        case .tellingTime: return "Time"
        case .shapes: return "Shapes"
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
        case .wordProblems: return "📖"
        case .tellingTime: return "🕐"
        case .shapes: return "🔷"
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
    case clockFace(hour: Int, minute: Int)
    case shapeSides(name: String, sides: Int, count: Int)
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
        case .wordProblems:
            return makeWordProblem(difficulty: difficulty)
        case .tellingTime:
            return makeTellingTime(difficulty: difficulty)
        case .shapes:
            return makeShapes(difficulty: difficulty)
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

    private static func makeWordProblem(difficulty: MathDifficulty) -> MathProblem {
        // Friendly one-step story problems about art, animals, and snacks.
        struct Story {
            let prompt: String
            let spoken: String
            let answer: Int
            let hints: [String]
            let aid: MathVisualAid
        }
        let gentle = difficulty == .gentle
        let a = gentle ? Int.random(in: 6...28) : Int.random(in: 24...86)
        let b = gentle ? Int.random(in: 3...19) : Int.random(in: 15...58)
        let groups = Int.random(in: 3...6)
        let perGroup = gentle ? Int.random(in: 3...6) : Int.random(in: 6...9)
        let stories: [Story] = [
            Story(
                prompt: "You have \(a) crayons. You buy \(b) more. How many crayons now?",
                spoken: "You have \(a) crayons. You buy \(b) more. How many crayons do you have now?",
                answer: a + b,
                hints: ["Buying more means we add: \(a) + \(b).",
                        "Add the ones first, then the tens.",
                        "\(a) + \(b) = \(a + b) crayons."],
                aid: .placeValue(a: a, b: b, isAddition: true)
            ),
            Story(
                prompt: "There are \(a + b) stickers. You give \(b) to a friend. How many are left?",
                spoken: "There are \(a + b) stickers. You give \(b) to a friend. How many stickers are left?",
                answer: a,
                hints: ["Giving away means we subtract: \(a + b) − \(b).",
                        "Count back \(b) from \(a + b), or think: \(b) + ? = \(a + b).",
                        "\(a + b) − \(b) = \(a) stickers left."],
                aid: .placeValue(a: a + b, b: b, isAddition: false)
            ),
            Story(
                prompt: "\(groups) friends each paint \(perGroup) pictures. How many pictures in all?",
                spoken: "\(groups) friends each paint \(perGroup) pictures. How many pictures in all?",
                answer: groups * perGroup,
                hints: ["Equal groups means we multiply: \(groups) × \(perGroup).",
                        "Count by \(perGroup)s, \(groups) times.",
                        "\(groups) × \(perGroup) = \(groups * perGroup) pictures."],
                aid: .equalGroups(total: groups * perGroup, groups: groups, perGroup: perGroup)
            ),
            Story(
                prompt: "\(groups * perGroup) cupcakes are shared equally by \(groups) kids. How many each?",
                spoken: "\(groups * perGroup) cupcakes are shared equally by \(groups) kids. How many cupcakes does each kid get?",
                answer: perGroup,
                hints: ["Sharing equally means we divide: \(groups * perGroup) ÷ \(groups).",
                        "Think of the times table: \(groups) × ? = \(groups * perGroup).",
                        "\(groups) × \(perGroup) = \(groups * perGroup), so each kid gets \(perGroup)."],
                aid: .equalGroups(total: groups * perGroup, groups: groups, perGroup: perGroup)
            ),
            Story(
                prompt: "A book has \(a + b) pages. You read \(b) pages. How many pages are left?",
                spoken: "A book has \(a + b) pages. You read \(b) pages. How many pages are left to read?",
                answer: a,
                hints: ["Pages left means subtract: \(a + b) − \(b).",
                        "Break \(b) into tens and ones to subtract in steps.",
                        "\(a + b) − \(b) = \(a) pages left."],
                aid: .placeValue(a: a + b, b: b, isAddition: false)
            ),
            Story(
                prompt: "You collect \(a) seashells on Monday and \(b) on Tuesday. How many in all?",
                spoken: "You collect \(a) seashells on Monday and \(b) seashells on Tuesday. How many seashells in all?",
                answer: a + b,
                hints: ["In all means we add: \(a) + \(b).",
                        "Add the ones, then add the tens.",
                        "\(a) + \(b) = \(a + b) seashells."],
                aid: .placeValue(a: a, b: b, isAddition: true)
            )
        ]
        let story = stories.randomElement() ?? stories[0]
        return MathProblem(
            id: UUID(),
            topic: .wordProblems,
            difficulty: difficulty,
            prompt: story.prompt,
            spokenPrompt: story.spoken,
            correctAnswerDisplay: "\(story.answer)",
            acceptedAnswers: ["\(story.answer)"],
            stepHints: story.hints,
            visualAid: story.aid,
            inputMode: .integer
        )
    }

    private static func makeTellingTime(difficulty: MathDifficulty) -> MathProblem {
        let hour = Int.random(in: 1...12)
        let minuteChoices = difficulty == .gentle ? [0, 30] : [0, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55]
        let minute = minuteChoices.randomElement() ?? 0
        let minuteText = String(format: "%02d", minute)
        let askMinute = difficulty == .grade5 && Bool.random()
        if askMinute {
            return MathProblem(
                id: UUID(),
                topic: .tellingTime,
                difficulty: difficulty,
                prompt: "The clock shows \(hour):\(minuteText). How many minutes past \(hour)?",
                spokenPrompt: "The clock shows \(hour) \(minuteText). How many minutes past \(hour) is it?",
                correctAnswerDisplay: "\(minute)",
                acceptedAnswers: ["\(minute)"],
                stepHints: [
                    "The long hand points to the minutes.",
                    "Count by 5s around the clock: 5, 10, 15, 20…",
                    "The long hand is on \(minute / 5 == 0 ? 12 : minute / 5), so it is \(minute) minutes past \(hour)."
                ],
                visualAid: .clockFace(hour: hour, minute: minute),
                inputMode: .integer
            )
        }
        let addHours = difficulty == .gentle ? 1 : Int.random(in: 1...3)
        let laterHour = ((hour + addHours - 1) % 12) + 1
        return MathProblem(
            id: UUID(),
            topic: .tellingTime,
            difficulty: difficulty,
            prompt: "It is \(hour):\(minuteText) now. What hour will it be in \(addHours) hour\(addHours == 1 ? "" : "s")?",
            spokenPrompt: "It is \(hour) \(minuteText) now. What hour will it be in \(addHours) hour\(addHours == 1 ? "" : "s")?",
            correctAnswerDisplay: "\(laterHour)",
            acceptedAnswers: ["\(laterHour)", "\(laterHour):\(minuteText)"],
            stepHints: [
                "The short hand points to the hour: \(hour).",
                "Count forward \(addHours) hour\(addHours == 1 ? "" : "s") from \(hour). After 12 comes 1 again.",
                "\(hour) + \(addHours) hours makes \(laterHour):\(minuteText)."
            ],
            visualAid: .clockFace(hour: hour, minute: minute),
            inputMode: .integer
        )
    }

    private static func makeShapes(difficulty: MathDifficulty) -> MathProblem {
        struct ShapeFact {
            let name: String
            let sides: Int
            let emoji: String
        }
        let shapes = [
            ShapeFact(name: "triangle", sides: 3, emoji: "🔺"),
            ShapeFact(name: "square", sides: 4, emoji: "🟦"),
            ShapeFact(name: "rectangle", sides: 4, emoji: "▭"),
            ShapeFact(name: "pentagon", sides: 5, emoji: "⬠"),
            ShapeFact(name: "hexagon", sides: 6, emoji: "⬡"),
            ShapeFact(name: "octagon", sides: 8, emoji: "🛑")
        ]
        let shape = shapes.randomElement() ?? shapes[0]
        if difficulty == .grade5 && Bool.random() {
            let count = Int.random(in: 2...5)
            return MathProblem(
                id: UUID(),
                topic: .shapes,
                difficulty: difficulty,
                prompt: "\(shape.emoji) How many sides do \(count) \(shape.name)s have in all?",
                spokenPrompt: "How many sides do \(count) \(shape.name)s have in all?",
                correctAnswerDisplay: "\(count * shape.sides)",
                acceptedAnswers: ["\(count * shape.sides)"],
                stepHints: [
                    "One \(shape.name) has \(shape.sides) sides.",
                    "\(count) shapes means \(count) × \(shape.sides).",
                    "\(count) × \(shape.sides) = \(count * shape.sides) sides in all."
                ],
                visualAid: .shapeSides(name: shape.name, sides: shape.sides, count: count),
                inputMode: .integer
            )
        }
        return MathProblem(
            id: UUID(),
            topic: .shapes,
            difficulty: difficulty,
            prompt: "\(shape.emoji) How many sides does a \(shape.name) have?",
            spokenPrompt: "How many sides does a \(shape.name) have?",
            correctAnswerDisplay: "\(shape.sides)",
            acceptedAnswers: ["\(shape.sides)"],
            stepHints: [
                "Picture a \(shape.name) and count its straight edges.",
                "Touch each side as you count: 1, 2, 3…",
                "A \(shape.name) has \(shape.sides) sides."
            ],
            visualAid: .shapeSides(name: shape.name, sides: shape.sides, count: 1),
            inputMode: .integer
        )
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
