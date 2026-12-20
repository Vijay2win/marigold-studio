import XCTest
@testable import MarigoldStudio

final class MarigoldStudioTests: XCTestCase {

    // Every crossword must be internally consistent: answers fit the grid,
    // crossing letters agree, and the word bank always contains the answer
    // (that is her main "help me find the word" path).
    func testCrosswordPuzzlesAreConsistent() {
        XCTAssertEqual(CrosswordLibrary.puzzles.count, 20)
        for puzzle in CrosswordLibrary.puzzles {
            var grid: [String: Character] = [:]
            for clue in puzzle.clues {
                XCTAssertTrue(clue.wordBank.contains(clue.answer),
                              "\(puzzle.id)/\(clue.id): word bank missing answer")
                XCTAssertFalse(clue.easyHint.isEmpty)
                for (coord, letter) in zip(puzzle.clueCells(for: clue), Array(clue.answer)) {
                    XCTAssertTrue((0..<puzzle.rows).contains(coord.row))
                    XCTAssertTrue((0..<puzzle.cols).contains(coord.col))
                    if let existing = grid[coord.key] {
                        XCTAssertEqual(existing, letter,
                                       "\(puzzle.id): crossing conflict at \(coord.key)")
                    }
                    grid[coord.key] = letter
                }
            }
            // Solution grid agrees with the clue answers.
            let solution = puzzle.solutionGrid()
            for (key, letter) in grid {
                let parts = key.split(separator: ",").compactMap { Int($0) }
                XCTAssertEqual(solution[parts[0]][parts[1]], letter)
            }
        }
    }

    // Generated math problems must accept their own correct answer and
    // always carry step hints (she needs help, never a bare wrong mark).
    func testMathGeneratorProblemsAreSolvable() {
        for topic in MathTopic.allCases {
            for difficulty in MathDifficulty.allCases {
                for _ in 0..<60 {
                    let problem = MathGenerator.generate(topic: topic, difficulty: difficulty)
                    XCTAssertFalse(problem.stepHints.isEmpty, "\(topic) missing hints")
                    XCTAssertTrue(problem.isCorrect(input: problem.correctAnswerDisplay),
                                  "\(topic) \(problem.prompt) rejects \(problem.correctAnswerDisplay)")
                    XCTAssertFalse(problem.isCorrect(input: ""))
                }
            }
        }
    }

    func testMathAnswerNormalization() {
        XCTAssertEqual(MathProblem.normalize("$1,234.00"), "1234")
        XCTAssertEqual(MathProblem.normalize(" 3.50 "), "3.5")
        XCTAssertEqual(MathProblem.normalize("3/4"), "3/4")
    }

    // Sentence scenes: the sample sentence must be buildable from the slots,
    // so the builder always opens on a complete, correct sentence.
    func testSentenceScenesBuildSample() {
        for scene in WordStudioLibrary.scenes {
            for slot in scene.slots {
                XCTAssertTrue(slot.options.contains { scene.sampleSentence.contains($0) },
                              "\(scene.id)/\(slot.id): no option appears in sample")
            }
        }
    }

    func testWordCategoriesHaveWords() {
        for category in WordStudioLibrary.categories {
            XCTAssertFalse(category.words.isEmpty)
            for word in category.words {
                XCTAssertEqual(word.word, word.word.uppercased())
                XCTAssertTrue(word.sentence.lowercased().contains(word.word.lowercased()),
                              "\(word.word) not used in its sentence")
            }
        }
    }

    func testPixelTemplatesAreWellFormed() {
        for template in PixelArtLibrary.templates {
            XCTAssertEqual(template.grid.count, template.size)
            for row in template.grid {
                XCTAssertEqual(row.count, template.size)
                for value in row {
                    XCTAssertNotNil(PixelColor(rawValue: value))
                }
            }
            XCTAssertGreaterThan(template.filledCount, 0)
        }
    }

    func testWordBankShuffleIsStableAndComplete() {
        let bank = ["BRUSH", "CHALK", "FRAME", "PENCIL"]
        let first = bank.shuffledDeterministic(seed: "art_1d")
        let second = bank.shuffledDeterministic(seed: "art_1d")
        XCTAssertEqual(first, second)
        XCTAssertEqual(Set(first), Set(bank))
    }

    func testStoriesAreWellFormed() {
        XCTAssertEqual(StoryLibrary.stories.count, 10)
        for story in StoryLibrary.stories {
            XCTAssertEqual(story.sentences.count, 6, story.id)
            XCTAssertEqual(story.question.choices.count, 3, story.id)
            XCTAssertTrue(story.question.choices.indices.contains(story.question.correctIndex),
                          story.id)
            for sentence in story.sentences {
                XCTAssertTrue(sentence.hasSuffix("."), "\(story.id): \(sentence)")
            }
        }
    }

    func testContentVolume() {
        XCTAssertEqual(WordStudioLibrary.scenes.count, 24)
        XCTAssertEqual(WordStudioLibrary.categories.count, 12)
        XCTAssertEqual(WordStudioLibrary.categories.flatMap { $0.words }.count, 120)
        XCTAssertEqual(PixelArtLibrary.templates.count, 20)
        XCTAssertEqual(ColoringTemplate.allCases.count, 15)
        XCTAssertEqual(ArtIdeaLibrary.prompts.count, 36)
        XCTAssertEqual(MathTopic.allCases.count, 9)
    }

    @MainActor
    func testAppStatePersistsProgress() throws {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        let state = AppState(persistence: PersistenceService(baseDirectory: dir))
        state.addStars(5)
        state.markCrosswordComplete("art_studio")
        state.addSentence(SavedSentence(text: "I painted a rainbow.",
                                        emoji: "🎨", sceneTitle: "Painting Time"))

        let reloaded = AppState(persistence: PersistenceService(baseDirectory: dir))
        XCTAssertEqual(reloaded.stars, 5)
        XCTAssertTrue(reloaded.completedCrosswords.contains("art_studio"))
        XCTAssertEqual(reloaded.savedSentences.first?.text, "I painted a rainbow.")
        try? FileManager.default.removeItem(at: dir)
    }
}
