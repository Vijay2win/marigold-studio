import XCTest
@testable import MarigoldStudio

final class MarigoldStudioTests: XCTestCase {

    // Every crossword must be internally consistent: answers fit the grid,
    // crossing letters agree, and the word bank always contains the answer
    // (that is her main "help me find the word" path).
    func testCrosswordPuzzlesAreConsistent() {
        XCTAssertEqual(CrosswordLibrary.puzzles.count, 40)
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
        XCTAssertEqual(StoryLibrary.stories.count, 12)
        XCTAssertEqual(Set(StoryLibrary.stories.map(\.id)).count, 12)
        XCTAssertEqual(Set(StoryLibrary.stories.map(\.title)).count, 12)
        for story in StoryLibrary.stories {
            XCTAssertGreaterThanOrEqual(story.sentences.count, 12, story.id)
            XCTAssertEqual(story.questions.count, 4, story.id)
            for question in story.questions {
                XCTAssertEqual(question.choices.count, 3, story.id)
                XCTAssertTrue(question.choices.indices.contains(question.correctIndex),
                              story.id)
                XCTAssertFalse(question.question.isEmpty, story.id)
            }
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
        XCTAssertGreaterThanOrEqual(ColoringCatalog.pages.count, 130)
        XCTAssertEqual(ArtIdeaLibrary.prompts.count, 36)
        XCTAssertEqual(MathTopic.allCases.count, 9)
    }

    // The canvas must own the screen: two slim bars only, in both
    // orientations of a typical iPad (1180x820 landscape points).
    func testArtCanvasGetsMostOfScreen() {
        XCTAssertGreaterThan(ArtLayout.canvasHeightFraction(screenHeight: 820), 0.75)
        XCTAssertGreaterThan(ArtLayout.canvasHeightFraction(screenHeight: 1180), 0.82)
        XCTAssertLessThanOrEqual(ArtLayout.topBarHeight, 52)
        XCTAssertLessThanOrEqual(ArtLayout.toolbarHeight, 64)
        XCTAssertGreaterThanOrEqual(ArtLayout.iconButtonSize, 44)
    }

    func testArtToolsAndPalette() {
        XCTAssertEqual(ArtStudioView.ToolKind.allCases.count, 4)
        for kind in ArtStudioView.ToolKind.allCases {
            XCTAssertFalse(kind.label.isEmpty)
            XCTAssertFalse(kind.icon.isEmpty)
        }
    }

    func testArtIdeaPromptWraps() {
        let count = ArtIdeaLibrary.prompts.count
        XCTAssertEqual(ArtIdeaLibrary.prompt(at: 0), ArtIdeaLibrary.prompts[0])
        XCTAssertEqual(ArtIdeaLibrary.prompt(at: count), ArtIdeaLibrary.prompts[0])
        XCTAssertEqual(ArtIdeaLibrary.prompt(at: -1), ArtIdeaLibrary.prompts[count - 1])
        XCTAssertEqual(ArtIdeaLibrary.prompt(at: count * 3 + 2),
                       ArtIdeaLibrary.prompts[2])
    }

    func testBrainGamesDataIsValid() {
        for theme in MemoryMatchView.themes {
            XCTAssertEqual(theme.pairs.count, 6, theme.id)
            XCTAssertEqual(Set(theme.pairs.map { $0.1 }).count, 6,
                           "\(theme.id): duplicate words")
            XCTAssertEqual(Set(theme.pairs.map { $0.0 }).count, 6,
                           "\(theme.id): duplicate pictures")
        }
        for set in SortingGameView.sets {
            XCTAssertEqual(set.categories.count, set.level + 1, set.id)
            let names = Set(set.categories.map { $0.0 })
            for item in set.items {
                XCTAssertTrue(names.contains(item.2),
                              "\(set.id): \(item.1) sorts into unknown \(item.2)")
            }
            // Every basket gets used, roughly evenly.
            for name in names {
                XCTAssertGreaterThanOrEqual(
                    set.items.filter { $0.2 == name }.count, 3, set.id)
            }
            XCTAssertGreaterThanOrEqual(set.items.count, 8, set.id)
        }
    }

    func testAnimalQuizData() {
        for level in 1...3 {
            let animals = AnimalQuizView.animals.filter { $0.level == level }
            XCTAssertGreaterThanOrEqual(animals.count, 12, "level \(level)")
            XCTAssertEqual(Set(animals.map { $0.name }).count, animals.count)
            for animal in animals {
                XCTAssertFalse(animal.fact.isEmpty, animal.name)
            }
        }
    }

    func testTraceWordsAreClean() {
        XCTAssertEqual(Set(TraceView.traceWords).count, TraceView.traceWords.count)
        for word in TraceView.traceWords {
            XCTAssertEqual(word, word.lowercased())
            XCTAssertTrue(word.allSatisfy { $0.isLetter }, word)
            XCTAssertLessThanOrEqual(word.count, 8, word)
        }
    }

    func testRoomsAreDistinct() {
        XCTAssertEqual(StudioRoom.allCases.count, 10)
        XCTAssertEqual(Set(StudioRoom.allCases.map { $0.title }).count, 10)
        XCTAssertEqual(Set(StudioRoom.allCases.map { $0.emoji }).count, 10)
        for room in StudioRoom.allCases {
            XCTAssertFalse(room.subtitle.isEmpty, room.title)
        }
    }

    func testCaptionStartersEndWithSpace() {
        for starter in ArtIdeaLibrary.captionStarters {
            XCTAssertTrue(starter.hasSuffix(" "), starter)
        }
    }

    func testVoiceRankerPicksPremium() {
        func candidate(_ name: String, _ quality: Int,
                       language: String = "en-US") -> VoiceRanker.Candidate {
            VoiceRanker.Candidate(
                identifier: "com.apple.voice.\(name.lowercased())",
                name: name, language: language, quality: quality)
        }
        // Premium beats enhanced beats compact default.
        let voices = [candidate("Samantha", 1), candidate("Samantha", 2),
                      candidate("Zoe", 3), candidate("Ava", 3)]
        XCTAssertEqual(VoiceRanker.best(from: voices)?.name, "Ava")
        // Without premium, enhanced wins; en-US beats other English.
        XCTAssertEqual(VoiceRanker.best(from: [candidate("Samantha", 1),
                                               candidate("Daniel", 2, language: "en-GB"),
                                               candidate("Samantha", 2)])?.language,
                       "en-US")
        // Non-English never wins; empty is nil.
        XCTAssertNil(VoiceRanker.best(from: [candidate("Kyoko", 3, language: "ja-JP")]))
        XCTAssertNil(VoiceRanker.best(from: []))
    }

    func testColoringCatalogIsRich() {
        XCTAssertGreaterThanOrEqual(ColoringCatalog.pages.count, 130)
        XCTAssertEqual(Set(ColoringCatalog.pages.map { $0.id }).count,
                       ColoringCatalog.pages.count, "duplicate page ids")
        for category in ColoringCatalog.categories where category != "All" {
            XCTAssertGreaterThanOrEqual(
                ColoringCatalog.pages(in: category).count, 8, category)
        }
        // Every generated scene has a distinct seed so pages differ.
        let generated = ColoringCatalog.pages.filter {
            if case .classic = $0.kind { return false }
            return true
        }
        XCTAssertGreaterThanOrEqual(generated.count, 115)
        XCTAssertEqual(Set(generated.map { $0.seed }).count, generated.count)
    }

    func testDictationLibrary() {
        XCTAssertGreaterThan(DictationLibrary.totalCount, 100000)
        for level in 1...5 {
            var seen: Set<String> = []
            for index in 0..<400 {
                let sentence = DictationLibrary.sentence(level: level, index: index)
                XCTAssertTrue(sentence.hasSuffix("."), sentence)
                seen.insert(sentence)
            }
            XCTAssertGreaterThan(seen.count, 300, "level \(level) repeats too much")
        }
        // Complexity grows with level.
        let l1 = DictationLibrary.sentence(level: 1, index: 3)
        let l5 = DictationLibrary.sentence(level: 5, index: 3)
        XCTAssertLessThan(l1.split(separator: " ").count,
                          l5.split(separator: " ").count)
    }

    func testWordSplitterAndTypos() {
        XCTAssertEqual(WordSplitter.splitDisplay("butterfly"), "but-ter-fly")
        XCTAssertEqual(WordSplitter.splitDisplay("garden"), "gar-den")
        XCTAssertEqual(WordSplitter.split("cat"), ["cat"])
        XCTAssertTrue(TypoChecker.isClose("buterfly", to: "butterfly"))
        XCTAssertTrue(TypoChecker.isClose("gardn", to: "garden"))
        XCTAssertFalse(TypoChecker.isClose("zebra", to: "garden"))
        XCTAssertTrue(TypoChecker.help(typed: "gardn", target: "garden")
            .contains("gar-den"))
    }

    func testMathPraises() {
        XCTAssertGreaterThanOrEqual(MathView.mathPraises.count, 12)
        XCTAssertEqual(Set(MathView.mathPraises).count, MathView.mathPraises.count)
    }

    func testCrosswordWordPraises() {
        XCTAssertGreaterThanOrEqual(CrosswordPlayView.wordPraises.count, 12)
        XCTAssertEqual(Set(CrosswordPlayView.wordPraises).count,
                       CrosswordPlayView.wordPraises.count)
    }

    func testTraceSentences() {
        XCTAssertGreaterThanOrEqual(TraceView.traceSentences.count, 30)
        XCTAssertEqual(Set(TraceView.traceSentences).count,
                       TraceView.traceSentences.count)
        for sentence in TraceView.traceSentences {
            XCTAssertTrue(sentence.hasSuffix("."), sentence)
            XCTAssertGreaterThanOrEqual(sentence.split(separator: " ").count, 3,
                                        sentence)
        }
        XCTAssertGreaterThanOrEqual(TraceView.traceWords.count, 40)
        XCTAssertGreaterThanOrEqual(TraceView.praises.count, 12)
        XCTAssertEqual(Set(TraceView.praises).count, TraceView.praises.count)
    }

    func testKokoroNormalizationSpeaksNumbersAndSymbols() {
        // The Kokoro lexicon has no digit or symbol entries, so
        // anything numeric must be spelled out or it is skipped.
        let normalize = KokoroSpeechEngine.normalizedForSpeech
        XCTAssertEqual(normalize("What is 12 plus 7?"),
                       "What is twelve plus seven?")
        XCTAssertEqual(normalize("The answer is 105!"),
                       "The answer is one hundred five!")
        XCTAssertEqual(normalize("Level 3 has 4 groups."),
                       "Level three has four groups.")
        XCTAssertEqual(normalize("What is 3 over 4 plus 1 over 4?"),
                       "What is three over four plus one over four?")
        XCTAssertEqual(normalize("Add the dollars ($5 + $3 = $8) and "
                                 + "the cents (50¢ + 25¢ = 75¢)."),
                       "Add the dollars (five dollars plus three dollars "
                       + "equals eight dollars) and the cents (fifty cents "
                       + "plus twenty five cents equals seventy five cents).")
        XCTAssertEqual(normalize("The total is $5.50. You can type 5.50."),
                       "The total is five dollars and fifty cents. "
                       + "You can type five point five zero.")
        XCTAssertEqual(normalize("The clock shows 7 05. "
                                 + "How many minutes past 7 is it?"),
                       "The clock shows seven oh five. "
                       + "How many minutes past seven is it?")
        XCTAssertEqual(normalize("Find the next number: 3, 6, 9, 12."),
                       "Find the next number: three, six, nine, twelve.")
        XCTAssertEqual(normalize("🔥 3 in a row! On fire!"),
                       "three in a row! On fire!")
        XCTAssertEqual(normalize("Hippity hooray! You finished it!"),
                       "hip hooray! You finished it!")
        // No digits or symbols may survive normalization.
        for sample in ["What is 48 divided by 6?", "$12.75 and 15%",
                       "3/4 + 1/4 = 1", "7:30 or 7:00?"] {
            let spoken = normalize(sample)
            XCTAssertFalse(spoken.contains(where: { $0.isNumber }), spoken)
            XCTAssertFalse(spoken.contains("$"), spoken)
            XCTAssertFalse(spoken.contains("%"), spoken)
        }
        XCTAssertEqual(KokoroSpeechEngine.numberWords(0), "zero")
        XCTAssertEqual(KokoroSpeechEngine.numberWords(21), "twenty one")
        XCTAssertEqual(KokoroSpeechEngine.numberWords(340),
                       "three hundred forty")
        XCTAssertEqual(KokoroSpeechEngine.ordinalWords(1), "first")
        XCTAssertEqual(KokoroSpeechEngine.ordinalWords(23), "twenty third")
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
