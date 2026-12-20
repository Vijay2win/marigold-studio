import Foundation

struct StoryQuestion: Equatable {
    let question: String
    let choices: [String]
    let correctIndex: Int
}

struct ReadAlongStory: Identifiable, Equatable {
    let id: String
    let title: String
    let emoji: String
    let accentHex: String
    let sentences: [String]
    let question: StoryQuestion
}

enum StoryLibrary {
    static let stories: [ReadAlongStory] = [
        ReadAlongStory(
            id: "little_seed",
            title: "The Little Seed",
            emoji: "🌱",
            accentHex: "3B9E78",
            sentences: [
                "Mia planted a tiny seed in the soft brown soil.",
                "Every morning, she gave the seed a drink of water.",
                "The warm sun shone on the little garden.",
                "One day, a small green sprout popped out of the soil.",
                "The sprout grew taller and taller every week.",
                "Soon, a beautiful yellow sunflower smiled at Mia."
            ],
            question: StoryQuestion(
                question: "What grew from the tiny seed?",
                choices: ["A sunflower", "An apple tree", "A pumpkin"],
                correctIndex: 0
            )
        ),
        ReadAlongStory(
            id: "rainbow_fish",
            title: "The Rainbow Fish",
            emoji: "🐠",
            accentHex: "2A9D8F",
            sentences: [
                "Under the blue waves lived a fish with rainbow scales.",
                "The little fish loved to swim around the coral reef.",
                "One day, a small crab could not find its home.",
                "The rainbow fish said, I will help you look.",
                "Together they searched behind the shells and seaweed.",
                "At last, they found the crab's cozy home, and everyone cheered."
            ],
            question: StoryQuestion(
                question: "Who did the rainbow fish help?",
                choices: ["A turtle", "A crab", "A whale"],
                correctIndex: 1
            )
        ),
        ReadAlongStory(
            id: "kite_day",
            title: "Kite Day",
            emoji: "🪁",
            accentHex: "E86A5E",
            sentences: [
                "It was a windy Saturday at the park.",
                "Arjun held a bright red kite with a long tail.",
                "His sister ran with the string, laughing loudly.",
                "The kite rose higher and higher into the sky.",
                "It danced above the trees like a happy bird.",
                "When the wind slowed down, they packed the kite for tomorrow."
            ],
            question: StoryQuestion(
                question: "What color was the kite?",
                choices: ["Blue", "Green", "Red"],
                correctIndex: 2
            )
        ),
        ReadAlongStory(
            id: "moon_bakery",
            title: "The Moon Bakery",
            emoji: "🌙",
            accentHex: "7C5CBF",
            sentences: [
                "On the moon, there was a tiny bakery with a silver roof.",
                "Baker Luna made star-shaped cookies every night.",
                "The cookies sparkled with sugar and cinnamon.",
                "A little astronaut knocked on the bakery door.",
                "Luna gave him a warm cookie and a cup of moon milk.",
                "He smiled and said, this is the best bakery in the universe."
            ],
            question: StoryQuestion(
                question: "What shape were Baker Luna's cookies?",
                choices: ["Hearts", "Stars", "Circles"],
                correctIndex: 1
            )
        ),
        ReadAlongStory(
            id: "lost_umbrella",
            title: "The Lost Umbrella",
            emoji: "☂️",
            accentHex: "4A7EC7",
            sentences: [
                "Dark clouds gathered over the school.",
                "Rain began to fall, drop by drop.",
                "Sara opened her bag, but her umbrella was missing.",
                "Her friend Priya shared her big yellow umbrella.",
                "They walked home together, splashing in puddles.",
                "Sara said, thank you for being a kind friend."
            ],
            question: StoryQuestion(
                question: "How did Sara stay dry?",
                choices: ["She ran very fast", "Priya shared her umbrella", "The rain stopped"],
                correctIndex: 1
            )
        ),
        ReadAlongStory(
            id: "painting_elephant",
            title: "The Painting Elephant",
            emoji: "🐘",
            accentHex: "D45E8A",
            sentences: [
                "Ella the elephant loved colors more than anything.",
                "She dipped her trunk into a bucket of blue paint.",
                "With one big spray, she painted the sky on a wall.",
                "Then she added a golden sun and purple flowers.",
                "All the animals came to see her beautiful mural.",
                "Ella smiled and painted a rainbow over the top."
            ],
            question: StoryQuestion(
                question: "What did Ella paint first?",
                choices: ["The sky", "A rainbow", "Purple flowers"],
                correctIndex: 0
            )
        ),
        ReadAlongStory(
            id: "train_to_mountains",
            title: "Train to the Mountains",
            emoji: "🚂",
            accentHex: "E09132",
            sentences: [
                "The little train climbed slowly up the mountain.",
                "Clickety-clack went the wheels on the track.",
                "Outside the window, pine trees waved in the wind.",
                "A river sparkled far below the bridge.",
                "At the top, snow covered the ground like a white blanket.",
                "Everyone drank hot chocolate and watched the sunset."
            ],
            question: StoryQuestion(
                question: "What did everyone drink at the top?",
                choices: ["Orange juice", "Hot chocolate", "Lemonade"],
                correctIndex: 1
            )
        ),
        ReadAlongStory(
            id: "kind_gardener",
            title: "The Kind Gardener",
            emoji: "🌻",
            accentHex: "3B9E78",
            sentences: [
                "Old Mr. Rao grew tomatoes, beans, and marigolds.",
                "Every evening, he shared vegetables with his neighbors.",
                "One summer, the rain did not come for many days.",
                "The neighbors carried buckets of water to his garden.",
                "Soon the plants were green and happy again.",
                "Mr. Rao said, kindness grows the best garden of all."
            ],
            question: StoryQuestion(
                question: "How did the neighbors help Mr. Rao?",
                choices: ["They planted flowers", "They carried water", "They built a fence"],
                correctIndex: 1
            )
        ),
        ReadAlongStory(
            id: "dancing_stars",
            title: "The Dancing Stars",
            emoji: "⭐",
            accentHex: "7C5CBF",
            sentences: [
                "High above the quiet town, the stars began to twinkle.",
                "One small star wished she could dance.",
                "The moon played a soft, slow song.",
                "The little star twirled and sparkled with joy.",
                "Soon all the stars were dancing across the sky.",
                "Down below, a child whispered, look at the dancing stars."
            ],
            question: StoryQuestion(
                question: "Who played the song for the stars?",
                choices: ["The sun", "The wind", "The moon"],
                correctIndex: 2
            )
        ),
        ReadAlongStory(
            id: "birthday_picnic",
            title: "The Birthday Picnic",
            emoji: "🧺",
            accentHex: "E86A5E",
            sentences: [
                "Today was Grandma's birthday, and the sun was shining.",
                "The family spread a big blanket under a mango tree.",
                "There were sandwiches, sweet mangoes, and lemonade.",
                "Grandma blew out the candles on her cake.",
                "Everyone sang and clapped with big smiles.",
                "Grandma said, this is the happiest birthday ever."
            ],
            question: StoryQuestion(
                question: "Where did the family have the picnic?",
                choices: ["Under a mango tree", "At the beach", "In a restaurant"],
                correctIndex: 0
            )
        )
    ]
}
