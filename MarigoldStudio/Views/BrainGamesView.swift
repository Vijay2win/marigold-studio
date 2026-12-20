import SwiftUI

/// Calm thinking games: memory matching and sorting. No timers,
/// unlimited tries, everything is spoken.
struct BrainGamesView: View {
    enum Mode: String, CaseIterable, Identifiable {
        case memory = "Memory Match"
        case sorting = "Sorting Game"
        case animals = "Animal Names"
        var id: String { rawValue }
        var emoji: String {
            switch self {
            case .memory: return "🃏"
            case .sorting: return "🧺"
            case .animals: return "🦁"
            }
        }
    }

    @State private var mode: Mode = .memory

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                RoomHeader(emoji: "🧠", title: "Games",
                           subtitle: "Match and sort",
                           accent: StudioTheme.brainIndigo)
                HStack(spacing: 12) {
                    ForEach(Mode.allCases) { item in
                        ChoiceChip(text: item.rawValue, emoji: item.emoji,
                                   accent: StudioTheme.brainIndigo,
                                   isSelected: mode == item) {
                            mode = item
                        }
                    }
                    Spacer()
                }
                switch mode {
                case .memory:
                    MemoryMatchView()
                case .sorting:
                    SortingGameView()
                case .animals:
                    AnimalQuizView()
                }
            }
            .padding(16)
            .frame(maxWidth: 1100)
            .frame(maxWidth: .infinity)
        }
        .studioPage()
        .navigationTitle("Games")
        .navigationBarTitleDisplayMode(.inline)
        .studioHomeButton()
    }
}

// MARK: - Memory match

struct MemoryMatchView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var speech: SpeechService

    struct Card: Identifiable, Equatable {
        let id = UUID()
        let emoji: String
        let word: String
        var isFaceUp = false
        var isMatched = false
    }

    struct Theme: Identifiable {
        let id: String
        let title: String
        let emoji: String
        let pairs: [(String, String)]
    }

    static let themes: [Theme] = [
        Theme(id: "animals", title: "Animals", emoji: "🦁", pairs: [
            ("🦁", "lion"), ("🐘", "elephant"), ("🦋", "butterfly"),
            ("🐬", "dolphin"), ("🦉", "owl"), ("🐢", "turtle")
        ]),
        Theme(id: "food", title: "Yummy Food", emoji: "🍓", pairs: [
            ("🍓", "strawberry"), ("🥭", "mango"), ("🍰", "cake"),
            ("🍦", "ice cream"), ("🍇", "grapes"), ("🧁", "cupcake")
        ]),
        Theme(id: "nature", title: "Nature", emoji: "🌻", pairs: [
            ("🌻", "sunflower"), ("🌈", "rainbow"), ("🌙", "moon"),
            ("⭐", "star"), ("🌊", "wave"), ("🍂", "leaf")
        ]),
        Theme(id: "art", title: "Art Things", emoji: "🎨", pairs: [
            ("🎨", "palette"), ("🖌️", "brush"), ("✏️", "pencil"),
            ("🌈", "rainbow"), ("🦋", "butterfly"), ("🌸", "flower")
        ])
    ]

    @State private var theme: Theme = themes[0]
    @State private var cards: [Card] = []
    @State private var firstPick: UUID? = nil
    @State private var isChecking = false
    @State private var celebration: String? = nil

    private var matchedPairs: Int { cards.filter { $0.isMatched }.count / 2 }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 12) {
                ForEach(Self.themes) { item in
                    ChoiceChip(text: item.title, emoji: item.emoji,
                               accent: StudioTheme.brainIndigo,
                               isSelected: theme.id == item.id) {
                        theme = item
                        newGame()
                    }
                }
                Spacer()
                Text("\(matchedPairs) of \(theme.pairs.count) pairs found")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.brainIndigo)
                Button {
                    newGame()
                } label: {
                    Label("Shuffle", systemImage: "shuffle")
                }
                .buttonStyle(StudioSoftButtonStyle(tint: StudioTheme.brainIndigo))
            }

            Text("Tap two cards. Find the matching pictures!")
                .font(.system(.title3, design: .rounded))
                .foregroundStyle(StudioTheme.inkSecondary)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 16)], spacing: 16) {
                ForEach(cards) { card in
                    Button {
                        tap(card)
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .fill(card.isMatched
                                      ? StudioTheme.successGreenSoft
                                      : (card.isFaceUp ? Color.white : StudioTheme.brainIndigo))
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .strokeBorder(card.isMatched
                                              ? StudioTheme.successGreen
                                              : StudioTheme.brainIndigo.opacity(0.4),
                                              lineWidth: card.isMatched ? 3 : 1.5)
                            if card.isFaceUp || card.isMatched {
                                VStack(spacing: 6) {
                                    Text(card.emoji).font(.system(size: 58))
                                    Text(card.word)
                                        .font(.system(.headline, design: .rounded).weight(.bold))
                                        .foregroundStyle(StudioTheme.inkPrimary)
                                }
                            } else {
                                Text("⭐").font(.system(size: 44))
                            }
                        }
                        .frame(height: 150)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(card.isFaceUp || card.isMatched ? card.word : "Hidden card")
                }
            }
        }
        .padding(24)
        .studioCard(accent: StudioTheme.brainIndigo)
        .onAppear {
            if cards.isEmpty { newGame() }
        }
        .overlay {
            if let celebration {
                CelebrationOverlay(title: "All Pairs Found! 🃏🎉",
                                   message: celebration,
                                   starsEarned: 4) {
                    self.celebration = nil
                    newGame()
                }
            }
        }
    }

    private func newGame() {
        cards = theme.pairs.flatMap { pair in
            [Card(emoji: pair.0, word: pair.1), Card(emoji: pair.0, word: pair.1)]
        }.shuffled()
        firstPick = nil
        isChecking = false
    }

    private func tap(_ card: Card) {
        guard !isChecking,
              let index = cards.firstIndex(where: { $0.id == card.id }),
              !cards[index].isFaceUp, !cards[index].isMatched else { return }
        cards[index].isFaceUp = true
        speech.speak(cards[index].word)

        guard let firstID = firstPick,
              let firstIndex = cards.firstIndex(where: { $0.id == firstID }) else {
            firstPick = card.id
            return
        }
        firstPick = nil
        if cards[firstIndex].word == cards[index].word {
            cards[firstIndex].isMatched = true
            cards[index].isMatched = true
            speech.speak("You found two \(cards[index].word)s!")
            if cards.allSatisfy({ $0.isMatched }) {
                appState.addStars(4)
                celebration = "You matched every \(theme.title) pair. Super memory!"
                speech.speak("All pairs found! Super memory!")
            }
        } else {
            isChecking = true
            let a = firstIndex
            let b = index
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
                if a < cards.count { cards[a].isFaceUp = false }
                if b < cards.count { cards[b].isFaceUp = false }
                isChecking = false
            }
        }
    }
}

// MARK: - Sorting game

struct SortingGameView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var speech: SpeechService

    struct SortItem: Identifiable, Equatable {
        let id = UUID()
        let emoji: String
        let word: String
        let category: String
    }

    struct SortSet: Identifiable {
        let id: String
        let level: Int
        let title: String
        let emoji: String
        let categories: [(String, String)]   // (name, emoji)
        let items: [(String, String, String)] // (emoji, word, category)
    }

    static let sets: [SortSet] = [
        SortSet(id: "food_animals", level: 1, title: "Food or Animal?", emoji: "🍎",
                categories: [("Food", "🍎"), ("Animal", "🐶")],
                items: [("🍎", "apple", "Food"), ("🐶", "dog", "Animal"),
                        ("🍌", "banana", "Food"), ("🐱", "cat", "Animal"),
                        ("🧀", "cheese", "Food"), ("🦁", "lion", "Animal"),
                        ("🍇", "grapes", "Food"), ("🐢", "turtle", "Animal")]),
        SortSet(id: "sky_sea", level: 1, title: "Sky or Sea?", emoji: "🌊",
                categories: [("Sky", "☁️"), ("Sea", "🌊")],
                items: [("✈️", "airplane", "Sky"), ("🐠", "fish", "Sea"),
                        ("☁️", "cloud", "Sky"), ("🦀", "crab", "Sea"),
                        ("🪁", "kite", "Sky"), ("🐬", "dolphin", "Sea"),
                        ("🌙", "moon", "Sky"), ("⛵", "sailboat", "Sea")]),
        SortSet(id: "big_small", level: 1, title: "Big or Small?", emoji: "🐘",
                categories: [("Big", "🐘"), ("Small", "🐜")],
                items: [("🐘", "elephant", "Big"), ("🐜", "ant", "Small"),
                        ("🏔️", "mountain", "Big"), ("🐞", "ladybug", "Small"),
                        ("🐋", "whale", "Big"), ("🪶", "feather", "Small"),
                        ("🌳", "big tree", "Big"), ("🐝", "bee", "Small")]),
        SortSet(id: "colors", level: 1, title: "Warm or Cool Colors?", emoji: "🎨",
                categories: [("Warm", "🔥"), ("Cool", "❄️")],
                items: [("🔴", "red", "Warm"), ("🔵", "blue", "Cool"),
                        ("🟠", "orange", "Warm"), ("🟢", "green", "Cool"),
                        ("🟡", "yellow", "Warm"), ("🟣", "purple", "Cool"),
                        ("🌸", "pink", "Warm"), ("🌊", "teal", "Cool")]),
        // Level 2: three categories, trickier items
        SortSet(id: "land_water_air", level: 2, title: "Land, Water, or Air?", emoji: "🦁",
                categories: [("Land", "🦁"), ("Water", "🐠"), ("Air", "🦅")],
                items: [("🦁", "lion", "Land"), ("🐠", "fish", "Water"),
                        ("🦅", "eagle", "Air"), ("🐘", "elephant", "Land"),
                        ("🦈", "shark", "Water"), ("🦋", "butterfly", "Air"),
                        ("🦒", "giraffe", "Land"), ("🐙", "octopus", "Water"),
                        ("🦉", "owl", "Air"), ("🐴", "horse", "Land"),
                        ("🦀", "crab", "Water"), ("🐝", "bee", "Air")]),
        SortSet(id: "fruit_veg_sweet", level: 2, title: "Fruit, Vegetable, or Sweet?", emoji: "🍓",
                categories: [("Fruit", "🍓"), ("Vegetable", "🥕"), ("Sweet", "🍰")],
                items: [("🍓", "strawberry", "Fruit"), ("🥕", "carrot", "Vegetable"),
                        ("🍰", "cake", "Sweet"), ("🍇", "grapes", "Fruit"),
                        ("🥦", "broccoli", "Vegetable"), ("🍦", "ice cream", "Sweet"),
                        ("🍍", "pineapple", "Fruit"), ("🌽", "corn", "Vegetable"),
                        ("🍩", "donut", "Sweet"), ("🥭", "mango", "Fruit"),
                        ("🍆", "eggplant", "Vegetable"), ("🍪", "cookie", "Sweet")]),
        SortSet(id: "wheels_wings_sails", level: 2, title: "Wheels, Wings, or Sails?", emoji: "🚗",
                categories: [("Wheels", "🚗"), ("Wings", "✈️"), ("Sails", "⛵")],
                items: [("🚗", "car", "Wheels"), ("✈️", "airplane", "Wings"),
                        ("⛵", "sailboat", "Sails"), ("🚌", "bus", "Wheels"),
                        ("🚁", "helicopter", "Wings"), ("🚢", "ship", "Sails"),
                        ("🚲", "bicycle", "Wheels"), ("🪁", "kite", "Wings"),
                        ("🛶", "canoe", "Sails"), ("🚂", "train", "Wheels"),
                        ("🎈", "hot air balloon", "Wings"), ("🚤", "speedboat", "Sails")]),
        // Level 3: four categories, complex thinking
        SortSet(id: "animal_families", level: 3, title: "Mammal, Bird, Fish, or Insect?", emoji: "🦁",
                categories: [("Mammal", "🦁"), ("Bird", "🦅"), ("Fish", "🐠"), ("Insect", "🦋")],
                items: [("🦁", "lion", "Mammal"), ("🦅", "eagle", "Bird"),
                        ("🐠", "goldfish", "Fish"), ("🦋", "butterfly", "Insect"),
                        ("🐬", "dolphin", "Mammal"), ("🐧", "penguin", "Bird"),
                        ("🦈", "shark", "Fish"), ("🐝", "bee", "Insect"),
                        ("🦇", "bat", "Mammal"), ("🦉", "owl", "Bird"),
                        ("🐡", "pufferfish", "Fish"), ("🐞", "ladybug", "Insect"),
                        ("🐋", "whale", "Mammal"), ("🦩", "flamingo", "Bird"),
                        ("🐟", "salmon", "Fish"), ("🦗", "grasshopper", "Insect")]),
        SortSet(id: "food_groups", level: 3, title: "Fruit, Vegetable, Grain, or Dairy?", emoji: "🧀",
                categories: [("Fruit", "🍎"), ("Vegetable", "🥕"), ("Grain", "🍞"), ("Dairy", "🧀")],
                items: [("🍎", "apple", "Fruit"), ("🥕", "carrot", "Vegetable"),
                        ("🍞", "bread", "Grain"), ("🧀", "cheese", "Dairy"),
                        ("🍇", "grapes", "Fruit"), ("🥦", "broccoli", "Vegetable"),
                        ("🍚", "rice", "Grain"), ("🥛", "milk", "Dairy"),
                        ("🍌", "banana", "Fruit"), ("🌽", "corn", "Vegetable"),
                        ("🍝", "pasta", "Grain"), ("🍦", "ice cream", "Dairy"),
                        ("🍍", "pineapple", "Fruit"), ("🍆", "eggplant", "Vegetable"),
                        ("🥞", "pancakes", "Grain"), ("🧈", "butter", "Dairy")]),
        SortSet(id: "where_it_goes", level: 3, title: "Kitchen, Garden, School, or Beach?", emoji: "🏖️",
                categories: [("Kitchen", "🍳"), ("Garden", "🌻"), ("School", "🎒"), ("Beach", "🏖️")],
                items: [("🍳", "frying pan", "Kitchen"), ("🌻", "sunflower", "Garden"),
                        ("🎒", "backpack", "School"), ("🏖️", "umbrella", "Beach"),
                        ("🔪", "knife", "Kitchen"), ("🌱", "seedling", "Garden"),
                        ("✏️", "pencil", "School"), ("🐚", "seashell", "Beach"),
                        ("🍽️", "plate", "Kitchen"), ("🦋", "butterfly", "Garden"),
                        ("📚", "books", "School"), ("🏄", "surfboard", "Beach"),
                        ("🥄", "spoon", "Kitchen"), ("🌳", "tree", "Garden"),
                        ("🖍️", "crayons", "School"), ("🦀", "crab", "Beach")]),
        SortSet(id: "seasons", level: 3, title: "Spring, Summer, Fall, or Winter?", emoji: "🍂",
                categories: [("Spring", "🌸"), ("Summer", "☀️"), ("Fall", "🍂"), ("Winter", "❄️")],
                items: [("🌸", "blossom", "Spring"), ("☀️", "sunshine", "Summer"),
                        ("🍂", "falling leaves", "Fall"), ("❄️", "snowflake", "Winter"),
                        ("🐣", "baby chick", "Spring"), ("🍉", "watermelon", "Summer"),
                        ("🎃", "pumpkin", "Fall"), ("⛄", "snowman", "Winter"),
                        ("🌷", "tulip", "Spring"), ("🏊", "swimming", "Summer"),
                        ("🍎", "apple picking", "Fall"), ("🧣", "scarf", "Winter"),
                        ("🌦️", "spring rain", "Spring"), ("🍦", "ice cream", "Summer"),
                        ("🦃", "turkey", "Fall"), ("🎿", "skiing", "Winter")])

    ]

    static func sets(level: Int) -> [SortSet] {
        sets.filter { $0.level == level }
    }

    @State private var level = 1
    @State private var set: SortSet = sets[0]
    @State private var queue: [SortItem] = []
    @State private var sorted: [String: [SortItem]] = [:]
    @State private var wrongFlash = false
    @State private var celebration: String? = nil

    private var current: SortItem? { queue.first }
    private var sortedCount: Int { sorted.values.flatMap { $0 }.count }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 12) {
                ForEach(1...3, id: \.self) { item in
                    ChoiceChip(text: "Level \(item)", emoji: item == 1 ? "🌱" : (item == 2 ? "🌿" : "🌳"),
                               accent: StudioTheme.brainIndigo,
                               isSelected: level == item) {
                        level = item
                        set = Self.sets(level: item)[0]
                        newGame()
                        speech.speak("Level \(item). \(set.categories.count) groups to sort into!")
                    }
                }
                Spacer()
            }
            HStack(spacing: 12) {
                ForEach(Self.sets(level: level)) { item in
                    ChoiceChip(text: item.title, emoji: item.emoji,
                               accent: StudioTheme.brainIndigo,
                               isSelected: set.id == item.id) {
                        set = item
                        newGame()
                    }
                }
                Spacer()
                Text("\(sortedCount) of \(set.items.count) sorted")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(StudioTheme.brainIndigo)
            }

            if let current {
                VStack(spacing: 14) {
                    Text("Where does this belong?")
                        .font(.system(.title3, design: .rounded).weight(.semibold))
                        .foregroundStyle(StudioTheme.inkSecondary)
                    Text(current.emoji)
                        .font(.system(size: 96))
                        .padding(24)
                        .background(RoundedRectangle(cornerRadius: 28)
                            .fill(wrongFlash ? StudioTheme.artCoralSoft : StudioTheme.brainIndigoSoft))
                    Text(current.word)
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundStyle(StudioTheme.inkPrimary)
                    SpeakButton(text: current.word, tint: StudioTheme.brainIndigo,
                                label: "Hear the Word")
                }
                .frame(maxWidth: .infinity)

                HStack(spacing: 18) {
                    ForEach(set.categories, id: \.0) { category in
                        Button {
                            choose(category.0)
                        } label: {
                            VStack(spacing: 8) {
                                Text(category.1).font(.system(size: 44))
                                Text(category.0)
                                    .font(.system(.title2, design: .rounded).weight(.bold))
                                    .foregroundStyle(StudioTheme.inkPrimary)
                                if let items = sorted[category.0], !items.isEmpty {
                                    Text(items.map { $0.emoji }.joined(separator: " "))
                                        .font(.system(size: 26))
                                }
                            }
                            .padding(22)
                            .frame(maxWidth: .infinity)
                            .background(RoundedRectangle(cornerRadius: 24)
                                .fill(Color.white))
                            .overlay(RoundedRectangle(cornerRadius: 24)
                                .strokeBorder(StudioTheme.brainIndigo.opacity(0.45), lineWidth: 2))
                        }
                        .buttonStyle(.plain)
                    }
                }
            } else {
                Text("All sorted! 🎉")
                    .font(.system(.largeTitle, design: .rounded).weight(.bold))
                    .foregroundStyle(StudioTheme.successGreen)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 30)
                Button {
                    newGame()
                } label: {
                    Label("Play Again", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(StudioPillButtonStyle(background: StudioTheme.brainIndigo))
                .frame(maxWidth: .infinity)
            }
        }
        .padding(24)
        .studioCard(accent: StudioTheme.brainIndigo)
        .onAppear {
            if queue.isEmpty && sorted.isEmpty { newGame() }
        }
        .overlay {
            if let celebration {
                CelebrationOverlay(title: "Sorting Superstar! 🧺🎉",
                                   message: celebration,
                                   starsEarned: 3) {
                    self.celebration = nil
                    if level < 3 {
                        level += 1
                        set = Self.sets(level: level)[0]
                        newGame()
                        speech.speak("LEVEL UP! Level \(level) has \(set.categories.count) groups. You can do it, Shanvi!")
                    } else {
                        newGame()
                    }
                }
            }
        }
    }

    private func newGame() {
        queue = set.items.map { SortItem(emoji: $0.0, word: $0.1, category: $0.2) }.shuffled()
        sorted = [:]
        wrongFlash = false
    }

    private func choose(_ category: String) {
        guard let current else { return }
        if category == current.category {
            sorted[category, default: []].append(current)
            queue.removeFirst()
            wrongFlash = false
            speech.speak("Yes! \(current.word) belongs with \(category).")
            if queue.isEmpty {
                appState.addStars(3)
                celebration = "You sorted everything in \(set.title) correctly!"
                speech.speak("All sorted! Sorting superstar!")
            }
        } else {
            wrongFlash = true
            speech.speak("Good try! Think again. Where does \(current.word) belong?")
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                wrongFlash = false
            }
        }
    }
}
