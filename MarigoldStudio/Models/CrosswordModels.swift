import Foundation

enum ClueDirection: String, Codable, CaseIterable {
    case across
    case down

    var label: String {
        switch self {
        case .across: return "Across"
        case .down: return "Down"
        }
    }
}

struct CrosswordCellCoord: Hashable {
    let row: Int
    let col: Int

    var key: String { "\(row),\(col)" }
}

struct CrosswordClue: Identifiable, Codable, Equatable {
    let id: String
    let number: Int
    let direction: ClueDirection
    let row: Int
    let col: Int
    let answer: String
    let clue: String
    let easyHint: String
    let emoji: String
    let wordBank: [String]
}

struct CrosswordPuzzle: Identifiable, Equatable {
    let id: String
    let title: String
    let themeEmoji: String
    let accentHex: String
    let rows: Int
    let cols: Int
    let clues: [CrosswordClue]

    func clueCells(for clue: CrosswordClue) -> [CrosswordCellCoord] {
        let chars = Array(clue.answer)
        return chars.indices.map { i in
            switch clue.direction {
            case .across:
                return CrosswordCellCoord(row: clue.row, col: clue.col + i)
            case .down:
                return CrosswordCellCoord(row: clue.row + i, col: clue.col)
            }
        }
    }

    func solutionGrid() -> [[Character?]] {
        var grid: [[Character?]] = Array(
            repeating: Array(repeating: nil, count: cols),
            count: rows
        )
        for clue in clues {
            let chars = Array(clue.answer.uppercased())
            for (i, ch) in chars.enumerated() {
                let r = clue.direction == .across ? clue.row : clue.row + i
                let c = clue.direction == .across ? clue.col + i : clue.col
                if r >= 0 && r < rows && c >= 0 && c < cols {
                    grid[r][c] = ch
                }
            }
        }
        return grid
    }

    func cellNumbers() -> [String: Int] {
        var numbers: [String: Int] = [:]
        for clue in clues {
            let key = "\(clue.row),\(clue.col)"
            if numbers[key] == nil || clue.number < numbers[key]! {
                numbers[key] = clue.number
            }
        }
        return numbers
    }

    func clue(containing coord: CrosswordCellCoord, preferring direction: ClueDirection) -> CrosswordClue? {
        let matching = clues.filter { clueCells(for: $0).contains(coord) }
        if let preferred = matching.first(where: { $0.direction == direction }) {
            return preferred
        }
        return matching.first
    }
}

enum CrosswordLibrary {
    static let puzzles: [CrosswordPuzzle] = basePuzzles + generatedPuzzles

    static let basePuzzles: [CrosswordPuzzle] = [
        // 1. Art Studio (7x8)
        CrosswordPuzzle(
            id: "art_studio",
            title: "Art Studio",
            themeEmoji: "🎨",
            accentHex: "E86A5E",
            rows: 7,
            cols: 8,
            clues: [
                CrosswordClue(
                    id: "art_1d", number: 1, direction: .down, row: 0, col: 7, answer: "BRUSH",
                    clue: "Tool with soft bristles you dip into paint.",
                    easyHint: "Starts with B and rhymes with hush.",
                    emoji: "🖌️",
                    wordBank: ["BRUSH", "CHALK", "FRAME", "PENCIL"]
                ),
                CrosswordClue(
                    id: "art_2d", number: 2, direction: .down, row: 1, col: 1, answer: "DRAW",
                    clue: "To make a picture using a pencil, pen, or crayon.",
                    easyHint: "4 letters, starts with D.",
                    emoji: "✏️",
                    wordBank: ["DRAW", "FOLD", "CUT", "GLUE"]
                ),
                CrosswordClue(
                    id: "art_3a", number: 3, direction: .across, row: 1, col: 3, answer: "COLOR",
                    clue: "Red, blue, yellow, and lavender are each a _____.",
                    easyHint: "5 letters, starts with C and ends with R.",
                    emoji: "🌈",
                    wordBank: ["COLOR", "SHAPE", "PAPER", "LINE"]
                ),
                CrosswordClue(
                    id: "art_3d", number: 3, direction: .down, row: 1, col: 3, answer: "CANVAS",
                    clue: "The strong cloth surface artists paint on.",
                    easyHint: "6 letters, starts with CAN.",
                    emoji: "🖼️",
                    wordBank: ["CANVAS", "MARKER", "SKETCH", "STUDIO"]
                ),
                CrosswordClue(
                    id: "art_4a", number: 4, direction: .across, row: 3, col: 0, answer: "PAINT",
                    clue: "Colorful liquid you brush onto paper or canvas.",
                    easyHint: "5 letters, starts with P.",
                    emoji: "🎨",
                    wordBank: ["PAINT", "CHALK", "STAMP", "SHADE"]
                ),
                CrosswordClue(
                    id: "art_5a", number: 5, direction: .across, row: 5, col: 2, answer: "EASEL",
                    clue: "The wooden stand that holds up a painting.",
                    easyHint: "5 letters, starts with EA.",
                    emoji: "🪵",
                    wordBank: ["EASEL", "APRON", "WHEEL", "BOARD"]
                )
            ]
        ),

        // 2. Animal Friends (8x9)
        CrosswordPuzzle(
            id: "animal_friends",
            title: "Animal Friends",
            themeEmoji: "🐼",
            accentHex: "2A9D8F",
            rows: 8,
            cols: 9,
            clues: [
                CrosswordClue(
                    id: "ani_1d", number: 1, direction: .down, row: 0, col: 0, answer: "OTTER",
                    clue: "Playful river animal that floats on its back.",
                    easyHint: "5 letters, starts with OT.",
                    emoji: "🦦",
                    wordBank: ["OTTER", "KOALA", "MOOSE", "CAMEL"]
                ),
                CrosswordClue(
                    id: "ani_2a", number: 2, direction: .across, row: 2, col: 0, answer: "TIGER",
                    clue: "Big striped orange-and-black cat.",
                    easyHint: "5 letters, starts with T.",
                    emoji: "🐯",
                    wordBank: ["TIGER", "ZEBRA", "LLAMA", "HORSE"]
                ),
                CrosswordClue(
                    id: "ani_3d", number: 3, direction: .down, row: 2, col: 3, answer: "EAGLE",
                    clue: "Strong bird that soars high in the sky.",
                    easyHint: "5 letters, starts with EA.",
                    emoji: "🦅",
                    wordBank: ["EAGLE", "ROBIN", "DUCKS", "FINCH"]
                ),
                CrosswordClue(
                    id: "ani_4d", number: 4, direction: .down, row: 3, col: 7, answer: "PANDA",
                    clue: "Black-and-white bear that loves eating bamboo.",
                    easyHint: "5 letters, starts with PAN.",
                    emoji: "🐼",
                    wordBank: ["PANDA", "SLOTH", "BISON", "GECKO"]
                ),
                CrosswordClue(
                    id: "ani_5a", number: 5, direction: .across, row: 5, col: 1, answer: "DOLPHIN",
                    clue: "Smart, friendly sea mammal that jumps over waves.",
                    easyHint: "7 letters, starts with DOL.",
                    emoji: "🐬",
                    wordBank: ["DOLPHIN", "PENGUIN", "GIRAFFE", "OCTOPUS"]
                ),
                CrosswordClue(
                    id: "ani_6a", number: 6, direction: .across, row: 7, col: 5, answer: "BEAR",
                    clue: "Furry forest animal that loves berries and naps in winter.",
                    easyHint: "4 letters, rhymes with pear.",
                    emoji: "🐻",
                    wordBank: ["BEAR", "DEER", "WOLF", "FROG"]
                )
            ]
        ),

        // 3. Nature & Sky (8x8)
        CrosswordPuzzle(
            id: "nature_sky",
            title: "Nature & Sky",
            themeEmoji: "🌈",
            accentHex: "3B9E78",
            rows: 8,
            cols: 8,
            clues: [
                CrosswordClue(
                    id: "nat_1a", number: 1, direction: .across, row: 0, col: 0, answer: "FOREST",
                    clue: "A large area filled with many tall trees.",
                    easyHint: "6 letters, starts with FOR.",
                    emoji: "🌲",
                    wordBank: ["FOREST", "DESERT", "MEADOW", "GARDEN"]
                ),
                CrosswordClue(
                    id: "nat_2d", number: 2, direction: .down, row: 0, col: 4, answer: "SUNNY",
                    clue: "Bright weather when the sun shines clearly.",
                    easyHint: "5 letters, starts with SUN.",
                    emoji: "☀️",
                    wordBank: ["SUNNY", "WINDY", "FOGGY", "SNOWY"]
                ),
                CrosswordClue(
                    id: "nat_3d", number: 3, direction: .down, row: 1, col: 6, answer: "CLOUD",
                    clue: "White fluffy shape floating high in the sky.",
                    easyHint: "5 letters, starts with CL.",
                    emoji: "☁️",
                    wordBank: ["CLOUD", "STONE", "GRASS", "BROOK"]
                ),
                CrosswordClue(
                    id: "nat_4a", number: 4, direction: .across, row: 3, col: 1, answer: "RAINBOW",
                    clue: "Colorful arc in the sky after a rain shower.",
                    easyHint: "7 letters: RAIN + BOW.",
                    emoji: "🌈",
                    wordBank: ["RAINBOW", "THUNDER", "SUNRISE", "MORNING"]
                ),
                CrosswordClue(
                    id: "nat_4d", number: 4, direction: .down, row: 3, col: 1, answer: "RIVER",
                    clue: "Flowing stream of water that travels toward the sea.",
                    easyHint: "5 letters, starts with RIV.",
                    emoji: "🏞️",
                    wordBank: ["RIVER", "OCEAN", "CREEK", "PONDY"]
                ),
                CrosswordClue(
                    id: "nat_5a", number: 5, direction: .across, row: 6, col: 0, answer: "LEAF",
                    clue: "Green flat part growing on a tree branch.",
                    easyHint: "4 letters, starts with L.",
                    emoji: "🍃",
                    wordBank: ["LEAF", "ROOT", "SEED", "TWIG"]
                )
            ]
        ),

        // 4. Yummy Kitchen (7x9)
        CrosswordPuzzle(
            id: "yummy_kitchen",
            title: "Yummy Kitchen",
            themeEmoji: "🍕",
            accentHex: "E09132",
            rows: 7,
            cols: 9,
            clues: [
                CrosswordClue(
                    id: "kit_1a", number: 1, direction: .across, row: 0, col: 0, answer: "APPLE",
                    clue: "Crisp red or green fruit that grows on trees.",
                    easyHint: "5 letters, starts with A.",
                    emoji: "🍎",
                    wordBank: ["APPLE", "MANGO", "PEACH", "LEMON"]
                ),
                CrosswordClue(
                    id: "kit_2d", number: 2, direction: .down, row: 0, col: 2, answer: "PIZZA",
                    clue: "Warm round food topped with tomato sauce and cheese.",
                    easyHint: "5 letters with double Z.",
                    emoji: "🍕",
                    wordBank: ["PIZZA", "BREAD", "SALAD", "TOAST"]
                ),
                CrosswordClue(
                    id: "kit_3d", number: 3, direction: .down, row: 2, col: 8, answer: "HONEY",
                    clue: "Sweet golden syrup made by busy bees.",
                    easyHint: "5 letters, starts with HO.",
                    emoji: "🍯",
                    wordBank: ["HONEY", "SUGAR", "CREAM", "JELLY"]
                ),
                CrosswordClue(
                    id: "kit_4d", number: 4, direction: .down, row: 3, col: 5, answer: "CAKE",
                    clue: "Sweet frosted dessert served on birthdays.",
                    easyHint: "4 letters, rhymes with bake.",
                    emoji: "🎂",
                    wordBank: ["CAKE", "SOUP", "RICE", "CORN"]
                ),
                CrosswordClue(
                    id: "kit_5a", number: 5, direction: .across, row: 4, col: 1, answer: "PASTA",
                    clue: "Italian food like spaghetti or macaroni.",
                    easyHint: "5 letters, starts with PAS.",
                    emoji: "🍝",
                    wordBank: ["PASTA", "BAGEL", "CURRY", "TACOS"]
                ),
                CrosswordClue(
                    id: "kit_6a", number: 6, direction: .across, row: 6, col: 4, answer: "BERRY",
                    clue: "Small juicy fruit like a straw_____ or blue_____.",
                    easyHint: "5 letters with double R.",
                    emoji: "🍓",
                    wordBank: ["BERRY", "GRAPE", "MELON", "OLIVE"]
                )
            ]
        ),

        // 5. School & Books (10x10)
        CrosswordPuzzle(
            id: "school_books",
            title: "School & Books",
            themeEmoji: "📚",
            accentHex: "7C5CBF",
            rows: 10,
            cols: 10,
            clues: [
                CrosswordClue(
                    id: "sch_1d", number: 1, direction: .down, row: 0, col: 1, answer: "PENCIL",
                    clue: "Wooden tool you sharpen for writing and sketching.",
                    easyHint: "6 letters, starts with PEN.",
                    emoji: "✏️",
                    wordBank: ["PENCIL", "ERASER", "FOLDER", "MARKER"]
                ),
                CrosswordClue(
                    id: "sch_2d", number: 2, direction: .down, row: 4, col: 4, answer: "DESK",
                    clue: "The small table where you sit and work in class.",
                    easyHint: "4 letters, starts with D.",
                    emoji: "🪑",
                    wordBank: ["DESK", "BOOK", "BELL", "QUIZ"]
                ),
                CrosswordClue(
                    id: "sch_3a", number: 3, direction: .across, row: 5, col: 0, answer: "GLOBE",
                    clue: "A round spinning model of planet Earth.",
                    easyHint: "5 letters, starts with GL.",
                    emoji: "🌍",
                    wordBank: ["GLOBE", "CHART", "RULER", "ATLAS"]
                ),
                CrosswordClue(
                    id: "sch_4a", number: 4, direction: .across, row: 6, col: 4, answer: "STORY",
                    clue: "A tale with characters, a beginning, middle, and end.",
                    easyHint: "5 letters, starts with ST.",
                    emoji: "📖",
                    wordBank: ["STORY", "NOVEL", "CLASS", "TOPIC"]
                ),
                CrosswordClue(
                    id: "sch_5d", number: 5, direction: .down, row: 6, col: 7, answer: "READ",
                    clue: "What you do with the words inside a book.",
                    easyHint: "4 letters, starts with R.",
                    emoji: "📚",
                    wordBank: ["READ", "DRAW", "EDIT", "TYPE"]
                ),
                CrosswordClue(
                    id: "sch_6a", number: 6, direction: .across, row: 8, col: 6, answer: "MATH",
                    clue: "School subject with numbers, fractions, and puzzles.",
                    easyHint: "4 letters, starts with M.",
                    emoji: "➗",
                    wordBank: ["MATH", "TEST", "HOME", "NOTE"]
                )
            ]
        ),

        // 6. Space Adventure (7x10)
        CrosswordPuzzle(
            id: "space_adventure",
            title: "Space Adventure",
            themeEmoji: "🪐",
            accentHex: "4A7EC7",
            rows: 7,
            cols: 10,
            clues: [
                CrosswordClue(
                    id: "spc_1d", number: 1, direction: .down, row: 0, col: 6, answer: "COMET",
                    clue: "Icy space object with a bright glowing tail.",
                    easyHint: "5 letters, starts with COM.",
                    emoji: "☄️",
                    wordBank: ["COMET", "EARTH", "VENUS", "PLUTO"]
                ),
                CrosswordClue(
                    id: "spc_2a", number: 2, direction: .across, row: 2, col: 0, answer: "MARS",
                    clue: "The famous dusty red planet.",
                    easyHint: "4 letters, starts with M.",
                    emoji: "🔴",
                    wordBank: ["MARS", "SUNS", "RING", "DUST"]
                ),
                CrosswordClue(
                    id: "spc_3d", number: 3, direction: .down, row: 2, col: 3, answer: "STAR",
                    clue: "Twinkling ball of light in the night sky.",
                    easyHint: "4 letters, starts with ST.",
                    emoji: "⭐",
                    wordBank: ["STAR", "VOID", "BEAM", "GLOW"]
                ),
                CrosswordClue(
                    id: "spc_4a", number: 4, direction: .across, row: 2, col: 6, answer: "MOON",
                    clue: "Bright round neighbor that circles Earth at night.",
                    easyHint: "4 letters with double O.",
                    emoji: "🌙",
                    wordBank: ["MOON", "SHIP", "NOVA", "DARK"]
                ),
                CrosswordClue(
                    id: "spc_5d", number: 5, direction: .down, row: 2, col: 8, answer: "ORBIT",
                    clue: "The curved path a planet takes around the Sun.",
                    easyHint: "5 letters, starts with ORB.",
                    emoji: "🔄",
                    wordBank: ["ORBIT", "SPACE", "SOLAR", "LIGHT"]
                ),
                CrosswordClue(
                    id: "spc_6a", number: 6, direction: .across, row: 4, col: 1, answer: "PLANET",
                    clue: "A huge round world like Earth, Jupiter, or Saturn.",
                    easyHint: "6 letters, starts with PL.",
                    emoji: "🪐",
                    wordBank: ["PLANET", "ROCKET", "GALAXY", "METEOR"]
                )
            ]
        ),

        // 7. Ocean World (8x9)
        CrosswordPuzzle(
            id: "ocean_world",
            title: "Ocean World",
            themeEmoji: "🌊",
            accentHex: "2A9D8F",
            rows: 8,
            cols: 9,
            clues: [
                CrosswordClue(
                    id: "ocn_1a", number: 1, direction: .across, row: 0, col: 5, answer: "CRAB",
                    clue: "Sea creature with claws that walks sideways on sand.",
                    easyHint: "4 letters, starts with CR.",
                    emoji: "🦀",
                    wordBank: ["CRAB", "FISH", "CLAM", "SEAL"]
                ),
                CrosswordClue(
                    id: "ocn_1d", number: 1, direction: .down, row: 0, col: 5, answer: "CORAL",
                    clue: "Colorful underwater reef home for tiny fish.",
                    easyHint: "5 letters, starts with COR.",
                    emoji: "🪸",
                    wordBank: ["CORAL", "SQUID", "PEARL", "WATER"]
                ),
                CrosswordClue(
                    id: "ocn_2a", number: 2, direction: .across, row: 2, col: 2, answer: "SHARK",
                    clue: "Fast ocean swimmer with a tall fin on its back.",
                    easyHint: "5 letters, starts with SH.",
                    emoji: "🦈",
                    wordBank: ["SHARK", "OTTER", "SQUID", "STING"]
                ),
                CrosswordClue(
                    id: "ocn_3a", number: 3, direction: .across, row: 4, col: 2, answer: "WHALE",
                    clue: "The largest animal in the ocean that sings songs.",
                    easyHint: "5 letters, starts with WH.",
                    emoji: "🐋",
                    wordBank: ["WHALE", "BEACH", "TIDES", "BOATS"]
                ),
                CrosswordClue(
                    id: "ocn_3d", number: 3, direction: .down, row: 4, col: 2, answer: "WAVE",
                    clue: "Rolling curl of blue water that splashes on shore.",
                    easyHint: "4 letters, rhymes with save.",
                    emoji: "🌊",
                    wordBank: ["WAVE", "SAND", "KELP", "REEF"]
                ),
                CrosswordClue(
                    id: "ocn_4a", number: 4, direction: .across, row: 7, col: 0, answer: "SHELL",
                    clue: "Pretty hard treasure you can pick up on the beach.",
                    easyHint: "5 letters with double L.",
                    emoji: "🐚",
                    wordBank: ["SHELL", "FLOAT", "DRIFT", "COAST"]
                )
            ]
        ),

        // 8. Music & Rhythm (8x7)
        CrosswordPuzzle(
            id: "music_rhythm",
            title: "Music & Rhythm",
            themeEmoji: "🎵",
            accentHex: "D45E8A",
            rows: 8,
            cols: 7,
            clues: [
                CrosswordClue(
                    id: "mus_1a", number: 1, direction: .across, row: 0, col: 3, answer: "SONG",
                    clue: "A tune with music that you can hum or sing.",
                    easyHint: "4 letters, starts with SO.",
                    emoji: "🎶",
                    wordBank: ["SONG", "BEAT", "BELL", "HARP"]
                ),
                CrosswordClue(
                    id: "mus_2d", number: 2, direction: .down, row: 0, col: 5, answer: "NOTE",
                    clue: "A single musical sound written on a staff line.",
                    easyHint: "4 letters, starts with N.",
                    emoji: "🎵",
                    wordBank: ["NOTE", "CHORD", "CLEF", "TUNE"]
                ),
                CrosswordClue(
                    id: "mus_3a", number: 3, direction: .across, row: 3, col: 1, answer: "FLUTE",
                    clue: "Thin silver wind instrument you blow gently across.",
                    easyHint: "5 letters, starts with FL.",
                    emoji: "🪈",
                    wordBank: ["FLUTE", "BANJO", "VIOLA", "CELLO"]
                ),
                CrosswordClue(
                    id: "mus_4d", number: 4, direction: .down, row: 3, col: 4, answer: "TEMPO",
                    clue: "The speed of music — fast or slow.",
                    easyHint: "5 letters, starts with TEM.",
                    emoji: "⏱️",
                    wordBank: ["TEMPO", "SCALE", "SOUND", "CHOIR"]
                ),
                CrosswordClue(
                    id: "mus_5a", number: 5, direction: .across, row: 5, col: 1, answer: "DRUM",
                    clue: "Round instrument you tap with sticks or hands.",
                    easyHint: "4 letters, starts with DR.",
                    emoji: "🥁",
                    wordBank: ["DRUM", "GONG", "Harp", "LUTE"].map { $0.uppercased() }
                ),
                CrosswordClue(
                    id: "mus_6a", number: 6, direction: .across, row: 7, col: 0, answer: "PIANO",
                    clue: "Large instrument with black and white keys.",
                    easyHint: "5 letters, starts with PI.",
                    emoji: "🎹",
                    wordBank: ["PIANO", "ORGAN", "VOCAL", "MUSIC"]
                )
            ]
        ),

        // 9. Cozy Home (7x11)
        CrosswordPuzzle(
            id: "cozy_home",
            title: "Cozy Home",
            themeEmoji: "🏡",
            accentHex: "E09132",
            rows: 7,
            cols: 11,
            clues: [
                CrosswordClue(
                    id: "hom_1d", number: 1, direction: .down, row: 0, col: 7, answer: "WINDOW",
                    clue: "Clear glass in a wall so sunlight shines inside.",
                    easyHint: "6 letters, starts with WIN.",
                    emoji: "🪟",
                    wordBank: ["WINDOW", "CARPET", "MIRROR", "CLOSET"]
                ),
                CrosswordClue(
                    id: "hom_2d", number: 2, direction: .down, row: 1, col: 10, answer: "GARDEN",
                    clue: "Sunny yard space where flowers and herbs grow.",
                    easyHint: "6 letters, starts with GAR.",
                    emoji: "🌷",
                    wordBank: ["GARDEN", "GARAGE", "PORCHY", "ATTICS"]
                ),
                CrosswordClue(
                    id: "hom_3d", number: 3, direction: .down, row: 2, col: 2, answer: "LAMP",
                    clue: "Turns on to give cozy light beside your bed.",
                    easyHint: "4 letters, starts with L.",
                    emoji: "💡",
                    wordBank: ["LAMP", "SOFA", "RUGS", "WALL"]
                ),
                CrosswordClue(
                    id: "hom_4a", number: 4, direction: .across, row: 3, col: 0, answer: "CHAIR",
                    clue: "Cozy seat with four legs and a back.",
                    easyHint: "5 letters, starts with CH.",
                    emoji: "🪑",
                    wordBank: ["CHAIR", "TABLE", "COUCH", "SHELF"]
                ),
                CrosswordClue(
                    id: "hom_5a", number: 5, direction: .across, row: 3, col: 7, answer: "DOOR",
                    clue: "You open this to walk into a room or house.",
                    easyHint: "4 letters with double O.",
                    emoji: "🚪",
                    wordBank: ["DOOR", "HALL", "ROOF", "STEP"]
                ),
                CrosswordClue(
                    id: "hom_6a", number: 6, direction: .across, row: 5, col: 2, answer: "PILLOW",
                    clue: "Soft cushion you rest your head on at bedtime.",
                    easyHint: "6 letters with double L.",
                    emoji: "🛏️",
                    wordBank: ["PILLOW", "SHEET", "TOWEL", "FRAME"]
                )
            ]
        ),

        // 10. Seasons & Weather (9x7)
        CrosswordPuzzle(
            id: "seasons_weather",
            title: "Seasons & Weather",
            themeEmoji: "🌸",
            accentHex: "7C5CBF",
            rows: 9,
            cols: 7,
            clues: [
                CrosswordClue(
                    id: "sea_1a", number: 1, direction: .across, row: 0, col: 0, answer: "STORM",
                    clue: "Weather with dark clouds, wind, and heavy rain.",
                    easyHint: "5 letters, starts with ST.",
                    emoji: "⛈️",
                    wordBank: ["STORM", "FROST", "SUNNY", "CLOUD"]
                ),
                CrosswordClue(
                    id: "sea_2d", number: 2, direction: .down, row: 0, col: 3, answer: "RAIN",
                    clue: "Water drops falling gently from gray clouds.",
                    easyHint: "4 letters, starts with R.",
                    emoji: "🌧️",
                    wordBank: ["RAIN", "MIST", "HAIL", "WIND"]
                ),
                CrosswordClue(
                    id: "sea_3a", number: 3, direction: .across, row: 3, col: 2, answer: "SNOW",
                    clue: "Soft white flakes that fall on cold winter days.",
                    easyHint: "4 letters, starts with SN.",
                    emoji: "❄️",
                    wordBank: ["SNOW", "COLD", "WARM", "FALL"]
                ),
                CrosswordClue(
                    id: "sea_4d", number: 4, direction: .down, row: 3, col: 5, answer: "WINTER",
                    clue: "The chilly season right after autumn.",
                    easyHint: "6 letters, starts with WIN.",
                    emoji: "☃️",
                    wordBank: ["WINTER", "SUMMER", "AUTUMN", "AUGUST"]
                ),
                CrosswordClue(
                    id: "sea_5a", number: 5, direction: .across, row: 5, col: 1, answer: "SPRING",
                    clue: "The season when flowers bloom and birds return.",
                    easyHint: "6 letters, starts with SPR.",
                    emoji: "🌷",
                    wordBank: ["SPRING", "BREEZE", "CHILLY", "FLOWER"]
                ),
                CrosswordClue(
                    id: "sea_6a", number: 6, direction: .across, row: 7, col: 0, answer: "BREEZE",
                    clue: "A gentle, pleasant puff of cool wind.",
                    easyHint: "6 letters with double E.",
                    emoji: "🍃",
                    wordBank: ["BREEZE", "SHOWER", "ICICLE", "SEASON"]
                )
            ]
        ),

        CrosswordPuzzle(
            id: "garden_day",
            title: "Garden Day",
            themeEmoji: "🌻",
            accentHex: "3B9E78",
            rows: 7,
            cols: 11,
            clues: [
                CrosswordClue(
                    id: "gar_1d", number: 1, direction: .down, row: 0, col: 2, answer: "LEAF",
                    clue: "The green flat part of a plant.",
                    easyHint: "4 letters, starts with L.",
                    emoji: "🍃",
                    wordBank: ["LEAF", "STEM", "ROOT", "VINE"]
                ),
                CrosswordClue(
                    id: "gar_2a", number: 2, direction: .across, row: 1, col: 0, answer: "BEE",
                    clue: "A buzzing insect that makes honey.",
                    easyHint: "3 letters, rhymes with tree.",
                    emoji: "🐝",
                    wordBank: ["BEE", "ANT", "FLY", "BUG"]
                ),
                CrosswordClue(
                    id: "gar_3d", number: 3, direction: .down, row: 2, col: 4, answer: "SOIL",
                    clue: "Brown earth where plants grow.",
                    easyHint: "4 letters, rhymes with oil.",
                    emoji: "🪴",
                    wordBank: ["SOIL", "SAND", "DIRT", "CLAY"]
                ),
                CrosswordClue(
                    id: "gar_4d", number: 4, direction: .down, row: 2, col: 6, answer: "SEEDS",
                    clue: "Tiny things you plant in soil to grow plants.",
                    easyHint: "5 letters, ends with S.",
                    emoji: "🌱",
                    wordBank: ["SEEDS", "ROOTS", "LEAF", "SOIL"]
                ),
                CrosswordClue(
                    id: "gar_5a", number: 5, direction: .across, row: 3, col: 2, answer: "FLOWER",
                    clue: "A pretty plant part with colorful petals.",
                    easyHint: "6 letters, starts with FL.",
                    emoji: "🌸",
                    wordBank: ["FLOWER", "GARDEN", "PETAL", "SEEDS"]
                ),
                CrosswordClue(
                    id: "gar_6a", number: 6, direction: .across, row: 6, col: 6, answer: "SUNNY",
                    clue: "Bright weather with lots of sunshine.",
                    easyHint: "5 letters with double N.",
                    emoji: "☀️",
                    wordBank: ["SUNNY", "CLOUD", "WINDY", "WARM"]
                )
            ]
        ),

        CrosswordPuzzle(
            id: "sports_fun",
            title: "Sports & Play",
            themeEmoji: "⚽",
            accentHex: "E86A5E",
            rows: 6,
            cols: 11,
            clues: [
                CrosswordClue(
                    id: "spo_1d", number: 1, direction: .down, row: 0, col: 3, answer: "RUN",
                    clue: "To move fast on your feet.",
                    easyHint: "3 letters, rhymes with sun.",
                    emoji: "🏃",
                    wordBank: ["RUN", "JUMP", "HOP", "SKIP"]
                ),
                CrosswordClue(
                    id: "spo_2a", number: 2, direction: .across, row: 0, col: 5, answer: "SOCCER",
                    clue: "A game where you kick a ball into a goal.",
                    easyHint: "6 letters with double C.",
                    emoji: "⚽",
                    wordBank: ["SOCCER", "TENNIS", "HOCKEY", "GOLF"]
                ),
                CrosswordClue(
                    id: "spo_2d", number: 2, direction: .down, row: 0, col: 5, answer: "SWIM",
                    clue: "To move through water with arms and legs.",
                    easyHint: "4 letters, starts with SW.",
                    emoji: "🏊",
                    wordBank: ["SWIM", "DIVE", "FLOAT", "SPLASH"]
                ),
                CrosswordClue(
                    id: "spo_3a", number: 3, direction: .across, row: 2, col: 1, answer: "TENNIS",
                    clue: "A racket game played over a net.",
                    easyHint: "6 letters with double N.",
                    emoji: "🎾",
                    wordBank: ["TENNIS", "SOCCER", "BADMINTON", "PINGPONG"]
                ),
                CrosswordClue(
                    id: "spo_3d", number: 3, direction: .down, row: 2, col: 1, answer: "TEAM",
                    clue: "Players who work together in a game.",
                    easyHint: "4 letters, starts with TE.",
                    emoji: "🤝",
                    wordBank: ["TEAM", "COACH", "FANS", "CLUB"]
                ),
                CrosswordClue(
                    id: "spo_4a", number: 4, direction: .across, row: 4, col: 0, answer: "BALL",
                    clue: "A round toy you throw, kick, and catch.",
                    easyHint: "4 letters with double L.",
                    emoji: "🏀",
                    wordBank: ["BALL", "BAT", "NET", "GOAL"]
                )
            ]
        ),

        CrosswordPuzzle(
            id: "body_health",
            title: "My Body",
            themeEmoji: "💪",
            accentHex: "D45E8A",
            rows: 9,
            cols: 8,
            clues: [
                CrosswordClue(
                    id: "bod_1d", number: 1, direction: .down, row: 0, col: 3, answer: "STRONG",
                    clue: "Having lots of muscle power.",
                    easyHint: "6 letters, starts with STR.",
                    emoji: "💪",
                    wordBank: ["STRONG", "HEALTHY", "ACTIVE", "BRAVE"]
                ),
                CrosswordClue(
                    id: "bod_2a", number: 2, direction: .across, row: 1, col: 0, answer: "TEETH",
                    clue: "You brush these twice a day.",
                    easyHint: "5 letters with double E.",
                    emoji: "🦷",
                    wordBank: ["TEETH", "TONGUE", "LIPS", "CHIN"]
                ),
                CrosswordClue(
                    id: "bod_3a", number: 3, direction: .across, row: 4, col: 1, answer: "HANDS",
                    clue: "You clap and wave with these.",
                    easyHint: "5 letters, ends with S.",
                    emoji: "🙌",
                    wordBank: ["HANDS", "FEET", "ARMS", "LEGS"]
                ),
                CrosswordClue(
                    id: "bod_3d", number: 3, direction: .down, row: 4, col: 1, answer: "HEART",
                    clue: "It beats in your chest and pumps blood.",
                    easyHint: "5 letters, starts with HE.",
                    emoji: "❤️",
                    wordBank: ["HEART", "BRAIN", "LUNGS", "BONES"]
                ),
                CrosswordClue(
                    id: "bod_4d", number: 4, direction: .down, row: 4, col: 5, answer: "SMILE",
                    clue: "What your mouth does when you are happy.",
                    easyHint: "5 letters, starts with SM.",
                    emoji: "😊",
                    wordBank: ["SMILE", "LAUGH", "GRIN", "WINK"]
                ),
                CrosswordClue(
                    id: "bod_5a", number: 5, direction: .across, row: 8, col: 3, answer: "SLEEP",
                    clue: "Resting at night so your body can grow.",
                    easyHint: "5 letters with double E.",
                    emoji: "😴",
                    wordBank: ["SLEEP", "DREAM", "REST", "NAP"]
                )
            ]
        ),

        CrosswordPuzzle(
            id: "travel_world",
            title: "Travel Time",
            themeEmoji: "✈️",
            accentHex: "4A7EC7",
            rows: 9,
            cols: 11,
            clues: [
                CrosswordClue(
                    id: "tra_1d", number: 1, direction: .down, row: 0, col: 2, answer: "ROAD",
                    clue: "Cars drive on this.",
                    easyHint: "4 letters, starts with RO.",
                    emoji: "🛣️",
                    wordBank: ["ROAD", "PATH", "LANE", "BRIDGE"]
                ),
                CrosswordClue(
                    id: "tra_2a", number: 2, direction: .across, row: 2, col: 0, answer: "BEACH",
                    clue: "Sandy land next to the ocean.",
                    easyHint: "5 letters, starts with BE.",
                    emoji: "🏖️",
                    wordBank: ["BEACH", "ISLAND", "COAST", "SHORE"]
                ),
                CrosswordClue(
                    id: "tra_3d", number: 3, direction: .down, row: 2, col: 4, answer: "HOTEL",
                    clue: "A building where travelers sleep.",
                    easyHint: "5 letters, starts with HO.",
                    emoji: "🏨",
                    wordBank: ["HOTEL", "MOTEL", "CABIN", "HOUSE"]
                ),
                CrosswordClue(
                    id: "tra_4a", number: 4, direction: .across, row: 4, col: 4, answer: "TICKET",
                    clue: "You show this to get on a plane or train.",
                    easyHint: "6 letters, starts with TI.",
                    emoji: "🎫",
                    wordBank: ["TICKET", "PASSPORT", "BAG", "SEAT"]
                ),
                CrosswordClue(
                    id: "tra_5d", number: 5, direction: .down, row: 4, col: 9, answer: "TRAIN",
                    clue: "It rolls on tracks and says choo-choo.",
                    easyHint: "5 letters, starts with TR.",
                    emoji: "🚂",
                    wordBank: ["TRAIN", "PLANE", "TRUCK", "BUS"]
                ),
                CrosswordClue(
                    id: "tra_6a", number: 6, direction: .across, row: 8, col: 6, answer: "PLANE",
                    clue: "It flies through the sky with wings.",
                    easyHint: "5 letters, rhymes with train.",
                    emoji: "✈️",
                    wordBank: ["PLANE", "TRAIN", "BOAT", "CAR"]
                )
            ]
        ),

        CrosswordPuzzle(
            id: "farm_friends",
            title: "Farm Friends",
            themeEmoji: "🚜",
            accentHex: "E09132",
            rows: 7,
            cols: 10,
            clues: [
                CrosswordClue(
                    id: "far_1d", number: 1, direction: .down, row: 0, col: 3, answer: "CHICKEN",
                    clue: "A bird that lays eggs and clucks.",
                    easyHint: "7 letters, starts with CH.",
                    emoji: "🐔",
                    wordBank: ["CHICKEN", "DUCK", "GOOSE", "TURKEY"]
                ),
                CrosswordClue(
                    id: "far_2a", number: 2, direction: .across, row: 1, col: 6, answer: "HAY",
                    clue: "Dry grass that farm animals eat.",
                    easyHint: "3 letters, rhymes with day.",
                    emoji: "🌾",
                    wordBank: ["HAY", "OATS", "CORN", "WHEAT"]
                ),
                CrosswordClue(
                    id: "far_2d", number: 2, direction: .down, row: 1, col: 6, answer: "HORSE",
                    clue: "A tall animal people can ride.",
                    easyHint: "5 letters, starts with HO.",
                    emoji: "🐴",
                    wordBank: ["HORSE", "COW", "PIG", "GOAT"]
                ),
                CrosswordClue(
                    id: "far_3a", number: 3, direction: .across, row: 3, col: 0, answer: "TRACTOR",
                    clue: "A farm machine with big back wheels.",
                    easyHint: "7 letters, starts with TR.",
                    emoji: "🚜",
                    wordBank: ["TRACTOR", "TRUCK", "PLOW", "WAGON"]
                ),
                CrosswordClue(
                    id: "far_4a", number: 4, direction: .across, row: 5, col: 6, answer: "EGGS",
                    clue: "Chickens lay these for breakfast.",
                    easyHint: "4 letters, ends with S.",
                    emoji: "🥚",
                    wordBank: ["EGGS", "NEST", "HAY", "CORN"]
                ),
                CrosswordClue(
                    id: "far_5a", number: 5, direction: .across, row: 6, col: 0, answer: "BARN",
                    clue: "A big red building where farm animals sleep.",
                    easyHint: "4 letters, rhymes with yarn.",
                    emoji: "🏚️",
                    wordBank: ["BARN", "SHED", "FENCE", "FIELD"]
                )
            ]
        ),

        CrosswordPuzzle(
            id: "space_more",
            title: "Space Explorers",
            themeEmoji: "🚀",
            accentHex: "7C5CBF",
            rows: 10,
            cols: 10,
            clues: [
                CrosswordClue(
                    id: "spa_1d", number: 1, direction: .down, row: 0, col: 9, answer: "COMET",
                    clue: "A space snowball with a glowing tail.",
                    easyHint: "5 letters, starts with CO.",
                    emoji: "☄️",
                    wordBank: ["COMET", "METEOR", "ORBIT", "GALAXY"]
                ),
                CrosswordClue(
                    id: "spa_2d", number: 2, direction: .down, row: 3, col: 7, answer: "EARTH",
                    clue: "The planet we all live on.",
                    easyHint: "5 letters, starts with EA.",
                    emoji: "🌍",
                    wordBank: ["EARTH", "MARS", "VENUS", "SATURN"]
                ),
                CrosswordClue(
                    id: "spa_3a", number: 3, direction: .across, row: 4, col: 1, answer: "ASTRONAUT",
                    clue: "A person who travels into space.",
                    easyHint: "9 letters, starts with AS.",
                    emoji: "🧑‍🚀",
                    wordBank: ["ASTRONAUT", "PILOT", "SCIENTIST", "EXPLORER"]
                ),
                CrosswordClue(
                    id: "spa_4d", number: 4, direction: .down, row: 4, col: 2, answer: "STAR",
                    clue: "A tiny bright light in the night sky.",
                    easyHint: "4 letters, starts with ST.",
                    emoji: "⭐",
                    wordBank: ["STAR", "MOON", "COMET", "ORBIT"]
                ),
                CrosswordClue(
                    id: "spa_5d", number: 5, direction: .down, row: 4, col: 4, answer: "ROCKET",
                    clue: "It blasts off into space.",
                    easyHint: "6 letters, starts with RO.",
                    emoji: "🚀",
                    wordBank: ["ROCKET", "COMET", "PLANET", "STAR"]
                ),
                CrosswordClue(
                    id: "spa_6a", number: 6, direction: .across, row: 9, col: 0, answer: "ORBIT",
                    clue: "The path a planet travels around the sun.",
                    easyHint: "5 letters, starts with OR.",
                    emoji: "🪐",
                    wordBank: ["ORBIT", "CIRCLE", "PATH", "RING"]
                )
            ]
        ),

        CrosswordPuzzle(
            id: "ocean_more",
            title: "Under the Sea",
            themeEmoji: "🐠",
            accentHex: "2A9D8F",
            rows: 10,
            cols: 8,
            clues: [
                CrosswordClue(
                    id: "oce_1d", number: 1, direction: .down, row: 0, col: 6, answer: "PEARL",
                    clue: "A shiny round jewel found inside an oyster.",
                    easyHint: "5 letters, starts with PE.",
                    emoji: "🦪",
                    wordBank: ["PEARL", "SHELL", "CORAL", "GEM"]
                ),
                CrosswordClue(
                    id: "oce_2a", number: 2, direction: .across, row: 1, col: 1, answer: "TURTLE",
                    clue: "A slow animal with a hard shell.",
                    easyHint: "6 letters, starts with TU.",
                    emoji: "🐢",
                    wordBank: ["TURTLE", "CRAB", "SEAL", "FISH"]
                ),
                CrosswordClue(
                    id: "oce_3a", number: 3, direction: .across, row: 3, col: 3, answer: "SHARK",
                    clue: "A fish with very sharp teeth.",
                    easyHint: "5 letters, starts with SH.",
                    emoji: "🦈",
                    wordBank: ["SHARK", "WHALE", "OCTOPUS", "TURTLE"]
                ),
                CrosswordClue(
                    id: "oce_3d", number: 3, direction: .down, row: 3, col: 3, answer: "SHELL",
                    clue: "A hard cover a sea snail leaves on the sand.",
                    easyHint: "5 letters with double L.",
                    emoji: "🐚",
                    wordBank: ["SHELL", "PEARL", "ROCK", "SAND"]
                ),
                CrosswordClue(
                    id: "oce_4a", number: 4, direction: .across, row: 5, col: 0, answer: "WAVE",
                    clue: "Ocean water that rolls toward the beach.",
                    easyHint: "4 letters, rhymes with cave.",
                    emoji: "🌊",
                    wordBank: ["WAVE", "TIDE", "FOAM", "SPLASH"]
                ),
                CrosswordClue(
                    id: "oce_4d", number: 4, direction: .down, row: 5, col: 0, answer: "WHALE",
                    clue: "The biggest animal in the ocean.",
                    easyHint: "5 letters, starts with WH.",
                    emoji: "🐋",
                    wordBank: ["WHALE", "SHARK", "SEAL", "CRAB"]
                )
            ]
        ),

        CrosswordPuzzle(
            id: "school_more",
            title: "School Day",
            themeEmoji: "🎒",
            accentHex: "4A7EC7",
            rows: 9,
            cols: 8,
            clues: [
                CrosswordClue(
                    id: "sch_1d", number: 1, direction: .down, row: 0, col: 1, answer: "PENCIL",
                    clue: "You write and draw with this.",
                    easyHint: "6 letters, starts with PE.",
                    emoji: "✏️",
                    wordBank: ["PENCIL", "CRAYON", "MARKER", "RULER"]
                ),
                CrosswordClue(
                    id: "sch_2d", number: 2, direction: .down, row: 0, col: 6, answer: "FRIEND",
                    clue: "Someone you like to play and learn with.",
                    easyHint: "6 letters, starts with FR.",
                    emoji: "🤝",
                    wordBank: ["FRIEND", "TEACHER", "SISTER", "COUSIN"]
                ),
                CrosswordClue(
                    id: "sch_3a", number: 3, direction: .across, row: 1, col: 0, answer: "TEACHER",
                    clue: "The person who helps you learn in class.",
                    easyHint: "7 letters, starts with TE.",
                    emoji: "🧑‍🏫",
                    wordBank: ["TEACHER", "PRINCIPAL", "FRIEND", "COACH"]
                ),
                CrosswordClue(
                    id: "sch_4a", number: 4, direction: .across, row: 3, col: 3, answer: "RULER",
                    clue: "A straight tool for measuring and drawing lines.",
                    easyHint: "5 letters, starts with RU.",
                    emoji: "📏",
                    wordBank: ["RULER", "PENCIL", "ERASER", "GLUE"]
                ),
                CrosswordClue(
                    id: "sch_4d", number: 4, direction: .down, row: 3, col: 3, answer: "RECESS",
                    clue: "Play time outside during the school day.",
                    easyHint: "6 letters with double S.",
                    emoji: "🛝",
                    wordBank: ["RECESS", "LUNCH", "CLASS", "LESSON"]
                ),
                CrosswordClue(
                    id: "sch_5a", number: 5, direction: .across, row: 7, col: 1, answer: "DESK",
                    clue: "A table where you do your school work.",
                    easyHint: "4 letters, starts with DE.",
                    emoji: "🪑",
                    wordBank: ["DESK", "CHAIR", "TABLE", "SHELF"]
                )
            ]
        ),

        CrosswordPuzzle(
            id: "music_more",
            title: "Music Makers",
            themeEmoji: "🎸",
            accentHex: "D45E8A",
            rows: 10,
            cols: 7,
            clues: [
                CrosswordClue(
                    id: "mus_1a", number: 1, direction: .across, row: 0, col: 0, answer: "GUITAR",
                    clue: "An instrument with strings you strum.",
                    easyHint: "6 letters, starts with GU.",
                    emoji: "🎸",
                    wordBank: ["GUITAR", "PIANO", "FLUTE", "HARP"]
                ),
                CrosswordClue(
                    id: "mus_2d", number: 2, direction: .down, row: 0, col: 5, answer: "RHYTHM",
                    clue: "The steady beat pattern in music.",
                    easyHint: "6 letters, starts with RH.",
                    emoji: "🥁",
                    wordBank: ["RHYTHM", "MELODY", "TEMPO", "CHORUS"]
                ),
                CrosswordClue(
                    id: "mus_3a", number: 3, direction: .across, row: 3, col: 2, answer: "FLUTE",
                    clue: "A long instrument you blow across.",
                    easyHint: "5 letters, starts with FL.",
                    emoji: "🪈",
                    wordBank: ["FLUTE", "HORN", "TRUMPET", "CLARINET"]
                ),
                CrosswordClue(
                    id: "mus_4a", number: 4, direction: .across, row: 5, col: 2, answer: "DRUM",
                    clue: "You hit this to make a beat.",
                    easyHint: "4 letters, starts with DR.",
                    emoji: "🥁",
                    wordBank: ["DRUM", "BELL", "HORN", "FLUTE"]
                ),
                CrosswordClue(
                    id: "mus_4d", number: 4, direction: .down, row: 5, col: 2, answer: "DANCE",
                    clue: "Moving your body to music.",
                    easyHint: "5 letters, starts with DA.",
                    emoji: "💃",
                    wordBank: ["DANCE", "SING", "CLAP", "TWIRL"]
                ),
                CrosswordClue(
                    id: "mus_5a", number: 5, direction: .across, row: 7, col: 0, answer: "SONG",
                    clue: "Words and music you sing together.",
                    easyHint: "4 letters, rhymes with long.",
                    emoji: "🎵",
                    wordBank: ["SONG", "TUNE", "BEAT", "NOTE"]
                )
            ]
        ),

        CrosswordPuzzle(
            id: "feelings",
            title: "Feelings",
            themeEmoji: "💛",
            accentHex: "E09132",
            rows: 6,
            cols: 11,
            clues: [
                CrosswordClue(
                    id: "fee_1d", number: 1, direction: .down, row: 0, col: 8, answer: "BRAVE",
                    clue: "Doing something even when it feels scary.",
                    easyHint: "5 letters, starts with BR.",
                    emoji: "🦁",
                    wordBank: ["BRAVE", "SHY", "KIND", "PROUD"]
                ),
                CrosswordClue(
                    id: "fee_2d", number: 2, direction: .down, row: 1, col: 3, answer: "LOVED",
                    clue: "Feeling cared for by your family.",
                    easyHint: "5 letters, starts with LO.",
                    emoji: "❤️",
                    wordBank: ["LOVED", "HAPPY", "SAFE", "WARM"]
                ),
                CrosswordClue(
                    id: "fee_3a", number: 3, direction: .across, row: 2, col: 1, answer: "PROUD",
                    clue: "Feeling good about something you did well.",
                    easyHint: "5 letters, starts with PR.",
                    emoji: "🌟",
                    wordBank: ["PROUD", "HAPPY", "BRAVE", "CALM"]
                ),
                CrosswordClue(
                    id: "fee_4a", number: 4, direction: .across, row: 2, col: 7, answer: "CALM",
                    clue: "Feeling peaceful and relaxed.",
                    easyHint: "4 letters, starts with CA.",
                    emoji: "🕊️",
                    wordBank: ["CALM", "ANGRY", "WORRIED", "EXCITED"]
                ),
                CrosswordClue(
                    id: "fee_5a", number: 5, direction: .across, row: 4, col: 3, answer: "EXCITED",
                    clue: "Feeling very eager and full of energy.",
                    easyHint: "7 letters, starts with EX.",
                    emoji: "🤩",
                    wordBank: ["EXCITED", "TIRED", "BORED", "CALM"]
                ),
                CrosswordClue(
                    id: "fee_6a", number: 6, direction: .across, row: 5, col: 0, answer: "KIND",
                    clue: "Being friendly and helpful to others.",
                    easyHint: "4 letters, rhymes with mind.",
                    emoji: "💛",
                    wordBank: ["KIND", "MEAN", "RUDE", "SAD"]
                )
            ]
        )
    ]
}
