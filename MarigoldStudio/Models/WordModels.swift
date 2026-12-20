import Foundation

struct SavedSentence: Identifiable, Codable, Equatable {
    let id: UUID
    let text: String
    let emoji: String
    let sceneTitle: String
    let createdAt: Date

    init(
        id: UUID = UUID(),
        text: String,
        emoji: String = "💬",
        sceneTitle: String = "My Writing",
        createdAt: Date = Date()
    ) {
        self.id = id
        self.text = text
        self.emoji = emoji
        self.sceneTitle = sceneTitle
        self.createdAt = createdAt
    }
}

struct SentenceSlot: Identifiable, Equatable {
    let id: String
    let label: String
    let accentHex: String
    let options: [String]
}

struct SentenceScene: Identifiable, Equatable {
    let id: String
    let title: String
    let emoji: String
    let promptQuestion: String
    let slots: [SentenceSlot]
    let sampleSentence: String
}

struct PracticeWord: Identifiable, Equatable {
    let id: String
    let word: String
    let emoji: String
    let sentence: String
}

struct WordCategory: Identifiable, Equatable {
    let id: String
    let title: String
    let emoji: String
    let accentHex: String
    let words: [PracticeWord]
}

enum WordStudioLibrary {
    static let scenes: [SentenceScene] = [
        SentenceScene(
            id: "painting",
            title: "Painting Time",
            emoji: "🎨",
            promptQuestion: "What are you painting today?",
            slots: [
                SentenceSlot(id: "who", label: "Who", accentHex: "7C5CBF", options: ["I", "My sister and I", "Today I", "In art studio, I"]),
                SentenceSlot(id: "action", label: "Action", accentHex: "E86A5E", options: ["am painting", "like drawing", "colored", "created"]),
                SentenceSlot(id: "what", label: "What", accentHex: "2A9D8F", options: ["a bright rainbow.", "a purple butterfly.", "a sunny flower garden.", "sparkling ocean waves."])
            ],
            sampleSentence: "I am painting a bright rainbow."
        ),
        SentenceScene(
            id: "park",
            title: "At the Park",
            emoji: "🌳",
            promptQuestion: "What do you like to do at the park?",
            slots: [
                SentenceSlot(id: "who", label: "Who", accentHex: "7C5CBF", options: ["I", "My family and I", "On weekends, I", "My friends and I"]),
                SentenceSlot(id: "action", label: "Action", accentHex: "E86A5E", options: ["love to walk", "play happily", "watch the birds", "ride my scooter"]),
                SentenceSlot(id: "what", label: "Where / With", accentHex: "2A9D8F", options: ["under the tall trees.", "near the green pond.", "in the warm sunshine.", "on the smooth path."])
            ],
            sampleSentence: "I love to walk under the tall trees."
        ),
        SentenceScene(
            id: "snack",
            title: "Favorite Snack",
            emoji: "🍓",
            promptQuestion: "What snack would you like to eat?",
            slots: [
                SentenceSlot(id: "who", label: "Starter", accentHex: "7C5CBF", options: ["I would like", "My favorite snack is", "Right now I want", "Please can I have"]),
                SentenceSlot(id: "action", label: "Describing Word", accentHex: "E86A5E", options: ["some sweet", "a bowl of fresh", "crunchy", "warm"]),
                SentenceSlot(id: "what", label: "Food", accentHex: "2A9D8F", options: ["strawberries and yogurt.", "mango slices.", "cheese crackers.", "pasta with sauce."])
            ],
            sampleSentence: "I would like some sweet strawberries and yogurt."
        ),
        SentenceScene(
            id: "rainy",
            title: "Rainy Afternoon",
            emoji: "🌧️",
            promptQuestion: "What do you do on a rainy day?",
            slots: [
                SentenceSlot(id: "who", label: "When / Who", accentHex: "7C5CBF", options: ["When it rains, I", "On rainy days, I", "Inside my room, I", "Today I"]),
                SentenceSlot(id: "action", label: "Action", accentHex: "E86A5E", options: ["sit cozy and", "listen to rain and", "drink warm milk and", "smile and"]),
                SentenceSlot(id: "what", label: "Activity", accentHex: "2A9D8F", options: ["paint colorful patterns.", "solve crossword puzzles.", "read a good story.", "draw by the window."])
            ],
            sampleSentence: "When it rains, I sit cozy and paint colorful patterns."
        ),
        SentenceScene(
            id: "school",
            title: "At School",
            emoji: "📚",
            promptQuestion: "What did you enjoy at school?",
            slots: [
                SentenceSlot(id: "who", label: "Starter", accentHex: "7C5CBF", options: ["At school, I", "In fifth grade, I", "Today I", "In class, I"]),
                SentenceSlot(id: "action", label: "Action", accentHex: "E86A5E", options: ["enjoyed", "finished", "practiced", "learned about"]),
                SentenceSlot(id: "what", label: "Subject / Fun", accentHex: "2A9D8F", options: ["art class and painting.", "spelling new words.", "fraction math problems.", "reading chapter books."])
            ],
            sampleSentence: "At school, I enjoyed spelling new words."
        ),
        SentenceScene(
            id: "pets",
            title: "Animal Friends",
            emoji: "🐶",
            promptQuestion: "Tell me about an animal you like!",
            slots: [
                SentenceSlot(id: "who", label: "Animal", accentHex: "7C5CBF", options: ["The cute puppy", "A playful dolphin", "The fluffy cat", "A gentle panda"]),
                SentenceSlot(id: "action", label: "Action", accentHex: "E86A5E", options: ["likes to", "loves to", "can quickly", "always wants to"]),
                SentenceSlot(id: "what", label: "What", accentHex: "2A9D8F", options: ["jump in the water.", "nap in the soft sun.", "eat crisp green bamboo.", "chase a bouncy ball."])
            ],
            sampleSentence: "The fluffy cat likes to nap in the soft sun."
        ),
        SentenceScene(
            id: "beach",
            title: "Beach Day",
            emoji: "🏖️",
            promptQuestion: "What is fun at the beach?",
            slots: [
                SentenceSlot(id: "who", label: "Who", accentHex: "7C5CBF", options: ["I", "At the beach, I", "My family and I", "In summer, I"]),
                SentenceSlot(id: "action", label: "Action", accentHex: "E86A5E", options: ["collected", "built", "watched", "splashed in"]),
                SentenceSlot(id: "what", label: "What", accentHex: "2A9D8F", options: ["shiny pink seashells.", "a tall sandcastle.", "the rolling blue waves.", "the cool ocean water."])
            ],
            sampleSentence: "At the beach, I collected shiny pink seashells."
        ),
        SentenceScene(
            id: "music",
            title: "Music Time",
            emoji: "🎵",
            promptQuestion: "How does music make you feel?",
            slots: [
                SentenceSlot(id: "who", label: "Starter", accentHex: "7C5CBF", options: ["I like", "Soft piano music", "This happy song", "My favorite tune"]),
                SentenceSlot(id: "action", label: "Action", accentHex: "E86A5E", options: ["makes me feel", "sounds so", "helps me stay", "is really"]),
                SentenceSlot(id: "what", label: "Feeling", accentHex: "2A9D8F", options: ["calm and peaceful.", "happy and bright.", "ready to paint.", "creative and proud."])
            ],
            sampleSentence: "Soft piano music makes me feel calm and peaceful."
        ),
        SentenceScene(
            id: "reading",
            title: "Reading a Book",
            emoji: "📖",
            promptQuestion: "What kind of story do you like?",
            slots: [
                SentenceSlot(id: "who", label: "Who", accentHex: "7C5CBF", options: ["I", "Before bed, I", "In my quiet chair, I", "Today I"]),
                SentenceSlot(id: "action", label: "Action", accentHex: "E86A5E", options: ["am reading", "found", "really liked", "imagined"]),
                SentenceSlot(id: "what", label: "Story", accentHex: "2A9D8F", options: ["a mystery story.", "a book about space.", "a tale about kind animals.", "a book full of art."])
            ],
            sampleSentence: "I am reading a tale about kind animals."
        ),
        SentenceScene(
            id: "dinner",
            title: "Family Dinner",
            emoji: "🍽️",
            promptQuestion: "What happened at dinner time?",
            slots: [
                SentenceSlot(id: "who", label: "Who", accentHex: "7C5CBF", options: ["We", "My family and I", "At dinner, I", "Tonight we"]),
                SentenceSlot(id: "action", label: "Action", accentHex: "E86A5E", options: ["ate delicious", "shared warm", "helped make", "enjoyed homemade"]),
                SentenceSlot(id: "what", label: "Meal", accentHex: "2A9D8F", options: ["rice and curry.", "cheesy pizza slices.", "soup and crispy bread.", "noodles with veggies."])
            ],
            sampleSentence: "My family and I ate delicious rice and curry."
        ),
        SentenceScene(
            id: "weekend",
            title: "Weekend Fun",
            emoji: "🌈",
            promptQuestion: "What is your plan for the weekend?",
            slots: [
                SentenceSlot(id: "who", label: "Starter", accentHex: "7C5CBF", options: ["On Saturday, I want to", "This weekend, I will", "I am excited to", "I hope we can"]),
                SentenceSlot(id: "action", label: "Action", accentHex: "E86A5E", options: ["visit", "create", "explore", "relax with"]),
                SentenceSlot(id: "what", label: "Plan", accentHex: "2A9D8F", options: ["the art museum.", "a brand new painting.", "my favorite puzzles.", "a movie night at home."])
            ],
            sampleSentence: "On Saturday, I want to visit the art museum."
        ),
        SentenceScene(
            id: "night",
            title: "Starry Night",
            emoji: "🌙",
            promptQuestion: "What do you see in the night sky?",
            slots: [
                SentenceSlot(id: "who", label: "Starter", accentHex: "7C5CBF", options: ["Tonight I see", "Up in the sky,", "Outside my window,", "Above the clouds,"]),
                SentenceSlot(id: "action", label: "What", accentHex: "E86A5E", options: ["a silver moon", "tiny bright stars", "a glowing planet", "soft dark clouds"]),
                SentenceSlot(id: "what", label: "Action / Ending", accentHex: "2A9D8F", options: ["shining brightly.", "twinkling overhead.", "floating peacefully.", "saying good night."])
            ],
            sampleSentence: "Tonight I see a silver moon shining brightly."
        ),
        SentenceScene(
            id: "morning",
            title: "Good Morning",
            emoji: "🌅",
            promptQuestion: "How does your morning start?",
            slots: [
                SentenceSlot(id: "who", label: "Starter", accentHex: "7C5CBF", options: ["In the morning, I", "When I wake up, I", "Every day, I", "After breakfast, I"]),
                SentenceSlot(id: "action", label: "Action", accentHex: "E86A5E", options: ["brush my teeth and", "eat breakfast and", "get dressed and", "smile and"]),
                SentenceSlot(id: "what", label: "Ending", accentHex: "2A9D8F", options: ["get ready for school.", "say good morning.", "pack my backpack.", "water the plants."])
            ],
            sampleSentence: "In the morning, I brush my teeth and get ready for school."
        ),
        SentenceScene(
            id: "birthday",
            title: "Birthday Party",
            emoji: "🎂",
            promptQuestion: "What happens at a birthday party?",
            slots: [
                SentenceSlot(id: "who", label: "Starter", accentHex: "7C5CBF", options: ["At the party, we", "For my birthday, I", "Today we", "My friends and I"]),
                SentenceSlot(id: "action", label: "Action", accentHex: "E86A5E", options: ["eat yummy", "sing and eat", "share", "blow out candles on"]),
                SentenceSlot(id: "what", label: "Ending", accentHex: "2A9D8F", options: ["chocolate cake.", "colorful balloons.", "sweet cupcakes.", "a big birthday cake."])
            ],
            sampleSentence: "At the party, we eat yummy chocolate cake."
        ),
        SentenceScene(
            id: "zoo",
            title: "At the Zoo",
            emoji: "🦁",
            promptQuestion: "What animals do you see at the zoo?",
            slots: [
                SentenceSlot(id: "who", label: "Starter", accentHex: "7C5CBF", options: ["At the zoo, I saw", "Today I watched", "Look, there is", "I like watching"]),
                SentenceSlot(id: "action", label: "Animal", accentHex: "E86A5E", options: ["a tall giraffe", "a sleepy lion", "a playful monkey", "a big elephant"]),
                SentenceSlot(id: "what", label: "Ending", accentHex: "2A9D8F", options: ["eating green leaves.", "resting in the shade.", "swinging on a branch.", "splashing in water."])
            ],
            sampleSentence: "At the zoo, I saw a tall giraffe eating green leaves."
        ),
        SentenceScene(
            id: "library",
            title: "Library Time",
            emoji: "📚",
            promptQuestion: "What do you do at the library?",
            slots: [
                SentenceSlot(id: "who", label: "Starter", accentHex: "7C5CBF", options: ["At the library, I", "In the quiet library, I", "Today I", "Every week, I"]),
                SentenceSlot(id: "action", label: "Action", accentHex: "E86A5E", options: ["choose", "read", "borrow", "look for"]),
                SentenceSlot(id: "what", label: "Ending", accentHex: "2A9D8F", options: ["a story about animals.", "a book with bright pictures.", "two new chapter books.", "a funny comic book."])
            ],
            sampleSentence: "At the library, I choose a story about animals."
        ),
        SentenceScene(
            id: "cooking",
            title: "Cooking Together",
            emoji: "👩‍🍳",
            promptQuestion: "What are you cooking today?",
            slots: [
                SentenceSlot(id: "who", label: "Starter", accentHex: "7C5CBF", options: ["In the kitchen, we", "Today we", "My family and I", "Together we"]),
                SentenceSlot(id: "action", label: "Action", accentHex: "E86A5E", options: ["mix and bake", "stir", "make", "decorate"]),
                SentenceSlot(id: "what", label: "Ending", accentHex: "2A9D8F", options: ["warm banana bread.", "a pot of vegetable soup.", "soft round rotis.", "cupcakes with sprinkles."])
            ],
            sampleSentence: "In the kitchen, we mix and bake warm banana bread."
        ),
        SentenceScene(
            id: "garden",
            title: "In the Garden",
            emoji: "🌻",
            promptQuestion: "What do you do in the garden?",
            slots: [
                SentenceSlot(id: "who", label: "Starter", accentHex: "7C5CBF", options: ["In the garden, I", "Outside, I", "Today I", "Every morning, I"]),
                SentenceSlot(id: "action", label: "Action", accentHex: "E86A5E", options: ["water", "plant", "watch", "pick"]),
                SentenceSlot(id: "what", label: "Ending", accentHex: "2A9D8F", options: ["the tall sunflowers.", "tiny tomato seeds.", "busy bees on flowers.", "fresh mint leaves."])
            ],
            sampleSentence: "In the garden, I water the tall sunflowers."
        ),
        SentenceScene(
            id: "swimming",
            title: "Swimming Pool",
            emoji: "🏊",
            promptQuestion: "What is fun at the swimming pool?",
            slots: [
                SentenceSlot(id: "who", label: "Starter", accentHex: "7C5CBF", options: ["At the pool, I", "In the water, I", "Today I", "With my friends, I"]),
                SentenceSlot(id: "action", label: "Action", accentHex: "E86A5E", options: ["swim and", "splash and", "float and", "kick and"]),
                SentenceSlot(id: "what", label: "Ending", accentHex: "2A9D8F", options: ["play with a beach ball.", "laugh in the sunshine.", "watch the blue water.", "practice my strokes."])
            ],
            sampleSentence: "At the pool, I swim and play with a beach ball."
        ),
        SentenceScene(
            id: "shopping",
            title: "At the Store",
            emoji: "🛒",
            promptQuestion: "What do we need from the store?",
            slots: [
                SentenceSlot(id: "who", label: "Starter", accentHex: "7C5CBF", options: ["At the store, we need", "Please can we buy", "Today we are buying", "I put in the cart"]),
                SentenceSlot(id: "action", label: "Describing", accentHex: "E86A5E", options: ["some fresh", "a box of", "sweet ripe", "crunchy"]),
                SentenceSlot(id: "what", label: "Ending", accentHex: "2A9D8F", options: ["strawberries and milk.", "colored pencils.", "mangoes.", "apple slices."])
            ],
            sampleSentence: "At the store, we need some fresh strawberries and milk."
        ),
        SentenceScene(
            id: "celebration",
            title: "Festival Lights",
            emoji: "🪔",
            promptQuestion: "How do we celebrate a festival?",
            slots: [
                SentenceSlot(id: "who", label: "Starter", accentHex: "7C5CBF", options: ["On the festival day, we", "Tonight we", "My family and I", "Together we"]),
                SentenceSlot(id: "action", label: "Action", accentHex: "E86A5E", options: ["light", "decorate the house with", "share sweets and", "wear new clothes and"]),
                SentenceSlot(id: "what", label: "Ending", accentHex: "2A9D8F", options: ["small clay lamps.", "bright colorful lights.", "smile with everyone.", "visit our friends."])
            ],
            sampleSentence: "On the festival day, we light small clay lamps."
        ),
        SentenceScene(
            id: "winter",
            title: "Winter Day",
            emoji: "❄️",
            promptQuestion: "What do you wear on a cold day?",
            slots: [
                SentenceSlot(id: "who", label: "Starter", accentHex: "7C5CBF", options: ["On a cold day, I wear", "In winter, I put on", "Today I am wearing", "Outside, I wear"]),
                SentenceSlot(id: "action", label: "Clothing", accentHex: "E86A5E", options: ["a warm purple jacket", "a soft wool scarf", "cozy mittens", "a fuzzy hat"]),
                SentenceSlot(id: "what", label: "Ending", accentHex: "2A9D8F", options: ["and drink hot milk.", "and watch the snow.", "and play outside.", "and stay warm."])
            ],
            sampleSentence: "On a cold day, I wear a warm purple jacket and drink hot milk."
        ),
        SentenceScene(
            id: "helping",
            title: "Helping at Home",
            emoji: "🏠",
            promptQuestion: "How do you help at home?",
            slots: [
                SentenceSlot(id: "who", label: "Starter", accentHex: "7C5CBF", options: ["At home, I help by", "Today I helped by", "Every day, I", "I like helping by"]),
                SentenceSlot(id: "action", label: "Action", accentHex: "E86A5E", options: ["watering", "tidying", "feeding", "setting"]),
                SentenceSlot(id: "what", label: "Ending", accentHex: "2A9D8F", options: ["the green plants.", "my art table.", "the hungry birds.", "the dinner table."])
            ],
            sampleSentence: "At home, I help by watering the green plants."
        ),
        SentenceScene(
            id: "dream",
            title: "My Dream",
            emoji: "🌠",
            promptQuestion: "What do you dream of doing?",
            slots: [
                SentenceSlot(id: "who", label: "Starter", accentHex: "7C5CBF", options: ["One day, I want to", "When I grow up, I will", "I dream of", "I hope to"]),
                SentenceSlot(id: "action", label: "Action", accentHex: "E86A5E", options: ["paint", "visit", "learn", "build"]),
                SentenceSlot(id: "what", label: "Ending", accentHex: "2A9D8F", options: ["a giant colorful mural.", "the mountains and ocean.", "to play the piano.", "a cozy treehouse."])
            ],
            sampleSentence: "One day, I want to paint a giant colorful mural."
        )
    ]

    static let categories: [WordCategory] = [
        WordCategory(
            id: "art",
            title: "Art & Colors",
            emoji: "🎨",
            accentHex: "E86A5E",
            words: [
                PracticeWord(id: "palette", word: "PALETTE", emoji: "🎨", sentence: "I mixed blue and yellow on my palette."),
                PracticeWord(id: "canvas", word: "CANVAS", emoji: "🖼️", sentence: "My new canvas is ready for painting."),
                PracticeWord(id: "watercolor", word: "WATERCOLOR", emoji: "💧", sentence: "Soft watercolor paints look dreamy."),
                PracticeWord(id: "sketch", word: "SKETCH", emoji: "✏️", sentence: "First I sketch a gentle flower outline."),
                PracticeWord(id: "gallery", word: "GALLERY", emoji: "🏛️", sentence: "I saved my favorite art in my gallery."),
                PracticeWord(id: "turquoise", word: "TURQUOISE", emoji: "🌊", sentence: "Turquoise is a beautiful ocean color."),
                PracticeWord(id: "lavender", word: "LAVENDER", emoji: "💜", sentence: "I painted the sky in soft lavender."),
                PracticeWord(id: "mosaic", word: "MOSAIC", emoji: "🧩", sentence: "A mosaic uses tiny colorful squares."),
                PracticeWord(id: "pattern", word: "PATTERN", emoji: "🔷", sentence: "I love making a repeating pattern."),
                PracticeWord(id: "shading", word: "SHADING", emoji: "🌗", sentence: "Shading makes my drawing look real.")
            ]
        ),
        WordCategory(
            id: "animals",
            title: "Animals",
            emoji: "🦋",
            accentHex: "2A9D8F",
            words: [
                PracticeWord(id: "dolphin", word: "DOLPHIN", emoji: "🐬", sentence: "The friendly dolphin leaped above the waves."),
                PracticeWord(id: "butterfly", word: "BUTTERFLY", emoji: "🦋", sentence: "A colorful butterfly landed on the petal."),
                PracticeWord(id: "penguin", word: "PENGUIN", emoji: "🐧", sentence: "The penguin waddled happily on the ice."),
                PracticeWord(id: "giraffe", word: "GIRAFFE", emoji: "🦒", sentence: "The tall giraffe reached the highest leaves."),
                PracticeWord(id: "squirrel", word: "SQUIRREL", emoji: "🐿️", sentence: "A busy squirrel hid acorns in the oak tree."),
                PracticeWord(id: "elephant", word: "ELEPHANT", emoji: "🐘", sentence: "The gentle elephant sprayed cool water."),
                PracticeWord(id: "flamingo", word: "FLAMINGO", emoji: "🦩", sentence: "A pink flamingo stood quietly in the lake."),
                PracticeWord(id: "hedgehog", word: "HEDGEHOG", emoji: "🦔", sentence: "The tiny hedgehog curled into a cozy ball."),
                PracticeWord(id: "panther", word: "PANTHER", emoji: "🐆", sentence: "The sleek panther moved silently through grass."),
                PracticeWord(id: "sparrow", word: "SPARROW", emoji: "🐦", sentence: "A cheerful sparrow sang near my window.")
            ]
        ),
        WordCategory(
            id: "nature",
            title: "Nature",
            emoji: "🌿",
            accentHex: "3B9E78",
            words: [
                PracticeWord(id: "rainbow", word: "RAINBOW", emoji: "🌈", sentence: "A bright rainbow appeared after the rain."),
                PracticeWord(id: "mountain", word: "MOUNTAIN", emoji: "🏔️", sentence: "Snow rested gently on the tall mountain."),
                PracticeWord(id: "waterfall", word: "WATERFALL", emoji: "💧", sentence: "The cool waterfall splashed into the river."),
                PracticeWord(id: "blossom", word: "BLOSSOM", emoji: "🌸", sentence: "Every spring blossom opened in the sun."),
                PracticeWord(id: "meadow", word: "MEADOW", emoji: "🌼", sentence: "Wildflowers bloomed across the green meadow."),
                PracticeWord(id: "breeze", word: "BREEZE", emoji: "🍃", sentence: "A gentle breeze swayed the tall grass."),
                PracticeWord(id: "horizon", word: "HORIZON", emoji: "🌅", sentence: "The golden sun dipped below the horizon."),
                PracticeWord(id: "canyon", word: "CANYON", emoji: "🏜️", sentence: "Layers of red rock lined the deep canyon."),
                PracticeWord(id: "pebble", word: "PEBBLE", emoji: "🪨", sentence: "I found a smooth pebble by the stream."),
                PracticeWord(id: "sunbeam", word: "SUNBEAM", emoji: "☀️", sentence: "A warm sunbeam glowed across my desk.")
            ]
        ),
        WordCategory(
            id: "grade5",
            title: "5th Grade Words",
            emoji: "🎓",
            accentHex: "7C5CBF",
            words: [
                PracticeWord(id: "curious", word: "CURIOUS", emoji: "🔍", sentence: "I feel curious about how planets spin."),
                PracticeWord(id: "imagine", word: "IMAGINE", emoji: "💭", sentence: "Close your eyes and imagine a bright castle."),
                PracticeWord(id: "creative", word: "CREATIVE", emoji: "✨", sentence: "You always share creative painting ideas."),
                PracticeWord(id: "discover", word: "DISCOVER", emoji: "🧭", sentence: "Today I will discover a new puzzle word."),
                PracticeWord(id: "fraction", word: "FRACTION", emoji: "🥧", sentence: "One half is a simple fraction."),
                PracticeWord(id: "harmony", word: "HARMONY", emoji: "🎶", sentence: "The colors worked together in harmony."),
                PracticeWord(id: "mystery", word: "MYSTERY", emoji: "🕵️", sentence: "We solved the fun mystery together."),
                PracticeWord(id: "observe", word: "OBSERVE", emoji: "👀", sentence: "Scientists carefully observe nature."),
                PracticeWord(id: "promise", word: "PROMISE", emoji: "🤝", sentence: "I always try to keep my promise."),
                PracticeWord(id: "balance", word: "BALANCE", emoji: "⚖️", sentence: "Good art has a lovely balance of shapes.")
            ]
        ),
        WordCategory(
            id: "adjectives",
            title: "Sparkle Words",
            emoji: "✨",
            accentHex: "D45E8A",
            words: [
                PracticeWord(id: "peaceful", word: "PEACEFUL", emoji: "🕊️", sentence: "The quiet morning felt very peaceful."),
                PracticeWord(id: "cheerful", word: "CHEERFUL", emoji: "😊", sentence: "Yellow sunflowers look cheerful."),
                PracticeWord(id: "sparkling", word: "SPARKLING", emoji: "✨", sentence: "The sparkling stars filled the night sky."),
                PracticeWord(id: "delicate", word: "DELICATE", emoji: "🌷", sentence: "The flower petals are soft and delicate."),
                PracticeWord(id: "brilliant", word: "BRILLIANT", emoji: "💡", sentence: "That was a brilliant idea for the puzzle."),
                PracticeWord(id: "graceful", word: "GRACEFUL", emoji: "🦢", sentence: "The swan glided in a graceful line."),
                PracticeWord(id: "cozy", word: "COZY", emoji: "🛋️", sentence: "My blanket feels warm and cozy."),
                PracticeWord(id: "vibrant", word: "VIBRANT", emoji: "🎨", sentence: "Her painting used vibrant reds and blues."),
                PracticeWord(id: "gentle", word: "GENTLE", emoji: "🌸", sentence: "I painted gentle swirls across the page."),
                PracticeWord(id: "proud", word: "PROUD", emoji: "🌟", sentence: "I feel proud when I finish a hard problem.")
            ]
        ),
        WordCategory(
            id: "food",
            title: "Kitchen & Treats",
            emoji: "🧁",
            accentHex: "E09132",
            words: [
                PracticeWord(id: "cupcake", word: "CUPCAKE", emoji: "🧁", sentence: "The vanilla cupcake had pink frosting."),
                PracticeWord(id: "pancake", word: "PANCAKE", emoji: "🥞", sentence: "A warm pancake tastes great with maple syrup."),
                PracticeWord(id: "noodles", word: "NOODLES", emoji: "🍜", sentence: "I ate yummy noodles with vegetables."),
                PracticeWord(id: "mango", word: "MANGO", emoji: "🥭", sentence: "Sweet golden mango is my favorite fruit."),
                PracticeWord(id: "waffle", word: "WAFFLE", emoji: "🧇", sentence: "We topped the crispy waffle with berries."),
                PracticeWord(id: "cookie", word: "COOKIE", emoji: "🍪", sentence: "The chocolate chip cookie smelled delicious."),
                PracticeWord(id: "smoothie", word: "SMOOTHIE", emoji: "🥤", sentence: "I blended a cold strawberry smoothie."),
                PracticeWord(id: "pretzel", word: "PRETZEL", emoji: "🥨", sentence: "The crunchy pretzel made a fun snack."),
                PracticeWord(id: "cinnamon", word: "CINNAMON", emoji: "🍞", sentence: "The kitchen smelled like warm cinnamon."),
                PracticeWord(id: "popcorn", word: "POPCORN", emoji: "🍿", sentence: "We shared a bowl of popcorn during the movie.")
            ]
        ),
        WordCategory(
            id: "schoolwords",
            title: "School Words",
            emoji: "🎒",
            accentHex: "4A7EC7",
            words: [
                PracticeWord(id: "teacher", word: "TEACHER", emoji: "🧑‍🏫", sentence: "My teacher reads us a story every day."),
                PracticeWord(id: "pencil", word: "PENCIL", emoji: "✏️", sentence: "I sharpen my pencil before art class."),
                PracticeWord(id: "backpack", word: "BACKPACK", emoji: "🎒", sentence: "My backpack has a rainbow zipper."),
                PracticeWord(id: "library", word: "LIBRARY", emoji: "📚", sentence: "The library is quiet and cozy."),
                PracticeWord(id: "homework", word: "HOMEWORK", emoji: "📝", sentence: "I finished my homework before dinner."),
                PracticeWord(id: "recess", word: "RECESS", emoji: "🛝", sentence: "We play tag together at recess."),
                PracticeWord(id: "science", word: "SCIENCE", emoji: "🔬", sentence: "Science class is full of surprises."),
                PracticeWord(id: "history", word: "HISTORY", emoji: "🏛️", sentence: "We learned history about ancient Egypt."),
                PracticeWord(id: "geography", word: "GEOGRAPHY", emoji: "🗺️", sentence: "Geography teaches us about maps and places."),
                PracticeWord(id: "classroom", word: "CLASSROOM", emoji: "🏫", sentence: "Our classroom has a sunny window.")
            ]
        ),
        WordCategory(
            id: "weather",
            title: "Weather",
            emoji: "🌦️",
            accentHex: "2A9D8F",
            words: [
                PracticeWord(id: "sunshine", word: "SUNSHINE", emoji: "☀️", sentence: "Warm sunshine makes the garden glow."),
                PracticeWord(id: "thunder", word: "THUNDER", emoji: "⛈️", sentence: "Loud thunder rumbled over the hills."),
                PracticeWord(id: "lightning", word: "LIGHTNING", emoji: "⚡", sentence: "Bright lightning flashed in the dark sky."),
                PracticeWord(id: "snowflake", word: "SNOWFLAKE", emoji: "❄️", sentence: "Each snowflake has its own pretty pattern."),
                PracticeWord(id: "umbrella", word: "UMBRELLA", emoji: "☂️", sentence: "I opened my umbrella in the rain."),
                PracticeWord(id: "rainbow", word: "RAINBOW", emoji: "🌈", sentence: "A rainbow arched over the wet street."),
                PracticeWord(id: "breeze", word: "BREEZE", emoji: "🍃", sentence: "A cool breeze moved the curtains."),
                PracticeWord(id: "foggy", word: "FOGGY", emoji: "🌫️", sentence: "The foggy morning hid the tall trees."),
                PracticeWord(id: "shower", word: "SHOWER", emoji: "🌧️", sentence: "A quick shower watered the flowers."),
                PracticeWord(id: "season", word: "SEASON", emoji: "🍂", sentence: "Autumn is my favorite season.")
            ]
        ),
        WordCategory(
            id: "oceanwords",
            title: "Ocean Words",
            emoji: "🐠",
            accentHex: "2A9D8F",
            words: [
                PracticeWord(id: "octopus", word: "OCTOPUS", emoji: "🐙", sentence: "The octopus has eight wiggly arms."),
                PracticeWord(id: "seahorse", word: "SEAHORSE", emoji: "🌊", sentence: "A tiny seahorse hid in the seaweed."),
                PracticeWord(id: "jellyfish", word: "JELLYFISH", emoji: "🪼", sentence: "The jellyfish glowed like a lamp."),
                PracticeWord(id: "starfish", word: "STARFISH", emoji: "⭐", sentence: "A starfish rested on the wet sand."),
                PracticeWord(id: "seashell", word: "SEASHELL", emoji: "🐚", sentence: "I found a pink seashell at the beach."),
                PracticeWord(id: "lighthouse", word: "LIGHTHOUSE", emoji: "🗼", sentence: "The lighthouse guides ships at night."),
                PracticeWord(id: "sailboat", word: "SAILBOAT", emoji: "⛵", sentence: "The sailboat glided across the bay."),
                PracticeWord(id: "anchor", word: "ANCHOR", emoji: "⚓", sentence: "The heavy anchor held the boat still."),
                PracticeWord(id: "treasure", word: "TREASURE", emoji: "💎", sentence: "Pirates buried treasure under the palm tree."),
                PracticeWord(id: "island", word: "ISLAND", emoji: "🏝️", sentence: "We swam near a small green island.")
            ]
        ),
        WordCategory(
            id: "spacewords",
            title: "Space Words",
            emoji: "🚀",
            accentHex: "7C5CBF",
            words: [
                PracticeWord(id: "rocket", word: "ROCKET", emoji: "🚀", sentence: "The rocket blasted into the sky."),
                PracticeWord(id: "planet", word: "PLANET", emoji: "🪐", sentence: "Saturn is a planet with big rings."),
                PracticeWord(id: "astronaut", word: "ASTRONAUT", emoji: "🧑‍🚀", sentence: "The astronaut floated inside the station."),
                PracticeWord(id: "telescope", word: "TELESCOPE", emoji: "🔭", sentence: "We looked at the moon through a telescope."),
                PracticeWord(id: "galaxy", word: "GALAXY", emoji: "🌌", sentence: "Our galaxy has billions of stars."),
                PracticeWord(id: "comet", word: "COMET", emoji: "☄️", sentence: "A comet streaked across the night."),
                PracticeWord(id: "orbit", word: "ORBIT", emoji: "🛰️", sentence: "The satellite stays in orbit around Earth."),
                PracticeWord(id: "eclipse", word: "ECLIPSE", emoji: "🌑", sentence: "During an eclipse the moon covers the sun."),
                PracticeWord(id: "gravity", word: "GRAVITY", emoji: "🍎", sentence: "Gravity pulls everything down to Earth."),
                PracticeWord(id: "universe", word: "UNIVERSE", emoji: "✨", sentence: "The universe is bigger than we can imagine.")
            ]
        ),
        WordCategory(
            id: "feelingswords",
            title: "Feelings",
            emoji: "💛",
            accentHex: "D45E8A",
            words: [
                PracticeWord(id: "happy", word: "HAPPY", emoji: "😊", sentence: "I feel happy when I paint."),
                PracticeWord(id: "brave", word: "BRAVE", emoji: "🦁", sentence: "She was brave at the dentist."),
                PracticeWord(id: "proud", word: "PROUD", emoji: "🌟", sentence: "I am proud of my crossword."),
                PracticeWord(id: "calm", word: "CALM", emoji: "🕊️", sentence: "Slow breathing helps me feel calm."),
                PracticeWord(id: "excited", word: "EXCITED", emoji: "🤩", sentence: "We are excited about the field trip."),
                PracticeWord(id: "grateful", word: "GRATEFUL", emoji: "🙏", sentence: "I am grateful for my family."),
                PracticeWord(id: "curious", word: "CURIOUS", emoji: "🔍", sentence: "A curious mind asks many questions."),
                PracticeWord(id: "patient", word: "PATIENT", emoji: "🐢", sentence: "Be patient while the paint dries."),
                PracticeWord(id: "confident", word: "CONFIDENT", emoji: "💪", sentence: "I feel confident reading out loud."),
                PracticeWord(id: "peaceful", word: "PEACEFUL", emoji: "🌸", sentence: "The garden feels peaceful in the morning.")
            ]
        ),
        WordCategory(
            id: "travelwords",
            title: "Travel Words",
            emoji: "🧳",
            accentHex: "E09132",
            words: [
                PracticeWord(id: "airplane", word: "AIRPLANE", emoji: "✈️", sentence: "The airplane flew above the clouds."),
                PracticeWord(id: "suitcase", word: "SUITCASE", emoji: "🧳", sentence: "I packed my suitcase with soft clothes."),
                PracticeWord(id: "passport", word: "PASSPORT", emoji: "🛂", sentence: "Keep your passport in a safe place."),
                PracticeWord(id: "journey", word: "JOURNEY", emoji: "🧭", sentence: "Our journey took us over tall mountains."),
                PracticeWord(id: "camera", word: "CAMERA", emoji: "📷", sentence: "I took a photo with my camera."),
                PracticeWord(id: "ticket", word: "TICKET", emoji: "🎫", sentence: "Show your ticket at the gate."),
                PracticeWord(id: "hotel", word: "HOTEL", emoji: "🏨", sentence: "Our hotel had a pool and a garden."),
                PracticeWord(id: "beach", word: "BEACH", emoji: "🏖️", sentence: "We built castles on the beach."),
                PracticeWord(id: "mountain", word: "MOUNTAIN", emoji: "🏔️", sentence: "Snow covered the top of the mountain."),
                PracticeWord(id: "adventure", word: "ADVENTURE", emoji: "🗺️", sentence: "Every trip is a new adventure.")
            ]
        )
    ]

    static let quickStarters: [String] = [
        "I like ",
        "Today I ",
        "My favorite ",
        "I painted ",
        "Look at my ",
        "I want to ",
        "I feel ",
        "Look at the ",
        "We are going to ",
        "My friend and I ",
        "I can ",
        "Thank you for "
    ]

    static let stampEmojis: [String] = [
        "🎨", "🌈", "🦋", "🌸", "⭐", "💜", "🍓", "🐱", "🌊", "🎵", "📚", "😊", "🌻", "🐬", "🚀", "🍰", "🌙", "❤️"
    ]
}
