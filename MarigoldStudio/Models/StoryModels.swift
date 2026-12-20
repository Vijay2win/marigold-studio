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
    let questions: [StoryQuestion]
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
                "She patted the soil gently with her warm hands.",
                "Every morning, she gave the seed a drink of water.",
                "She waited and watched, even when nothing seemed to happen.",
                "The warm sun shone on the little garden.",
                "A ladybug landed nearby, as if it were waiting too.",
                "One day, a small green sprout popped out of the soil.",
                "Mia clapped her hands and whispered, you did it.",
                "The sprout grew taller and taller every week.",
                "Strong leaves opened wide to catch the sunlight.",
                "Soon, a beautiful yellow sunflower smiled at Mia.",
                "Mia saved some seeds so she could plant a whole row next spring."
            ],
            questions: [
                StoryQuestion(
                    question: "What did Mia plant in the soil?",
                    choices: ["A tiny seed", "A small stone", "A yellow flower"],
                    correctIndex: 0
                ),
                StoryQuestion(
                    question: "Why did Mia give the seed water every morning?",
                    choices: ["To wash the soil away", "To help the seed grow", "To make a puddle"],
                    correctIndex: 1
                ),
                StoryQuestion(
                    question: "What popped out of the soil one day?",
                    choices: ["A ladybug", "A sunflower", "A small green sprout"],
                    correctIndex: 2
                ),
                StoryQuestion(
                    question: "How did the story end?",
                    choices: ["Mia saved seeds to plant a row next spring", "The sunflower fell over", "Mia stopped watering the garden"],
                    correctIndex: 0
                )
            ]
        ),
        ReadAlongStory(
            id: "rainbow_fish",
            title: "The Rainbow Fish",
            emoji: "🐠",
            accentHex: "2A9D8F",
            sentences: [
                "Under the blue waves lived a fish with rainbow scales.",
                "Her scales sparkled red, gold, green, and purple in the sunlight.",
                "The little fish loved to swim around the coral reef.",
                "She knew every shell, every rock, and every waving plant.",
                "One day, a small crab could not find its home.",
                "The crab clicked its claws and looked very worried.",
                "The rainbow fish said, I will help you look.",
                "Together they searched behind the shells and seaweed.",
                "They peeked inside a sunken teapot and under a flat stone.",
                "At last, they found the crab's cozy home, and everyone cheered.",
                "The crab waved a claw and said, thank you, my friend.",
                "The rainbow fish swam home, happy that helping felt so good."
            ],
            questions: [
                StoryQuestion(
                    question: "Where did the rainbow fish live?",
                    choices: ["In a river", "Under the blue waves", "In a fish tank"],
                    correctIndex: 1
                ),
                StoryQuestion(
                    question: "Who could not find its home?",
                    choices: ["A small crab", "A sea turtle", "A purple octopus"],
                    correctIndex: 0
                ),
                StoryQuestion(
                    question: "Where did they search together?",
                    choices: ["Behind shells and seaweed", "On the sandy beach", "Inside a boat"],
                    correctIndex: 0
                ),
                StoryQuestion(
                    question: "How did the rainbow fish feel at the end?",
                    choices: ["Worried and tired", "Angry at the crab", "Happy that helping felt good"],
                    correctIndex: 2
                )
            ]
        ),
        ReadAlongStory(
            id: "kite_day",
            title: "Kite Day",
            emoji: "🪁",
            accentHex: "E86A5E",
            sentences: [
                "It was a windy Saturday at the park.",
                "The grass rippled like green water in the breeze.",
                "Arjun held a bright red kite with a long tail.",
                "His sister ran with the string, laughing loudly.",
                "At first, the kite wobbled and dipped toward the ground.",
                "Arjun pulled the string gently and gave it more room.",
                "The kite rose higher and higher into the sky.",
                "It danced above the trees like a happy bird.",
                "A dog below barked at the kite and wagged its tail.",
                "Arjun and his sister took turns holding the string.",
                "When the wind slowed down, they packed the kite for tomorrow.",
                "Walking home, they planned to make a blue kite next."
            ],
            questions: [
                StoryQuestion(
                    question: "What was the weather like at the park?",
                    choices: ["Rainy", "Windy", "Snowy"],
                    correctIndex: 1
                ),
                StoryQuestion(
                    question: "What color was the kite?",
                    choices: ["Blue", "Green", "Red"],
                    correctIndex: 2
                ),
                StoryQuestion(
                    question: "What happened first when the kite went up?",
                    choices: ["It wobbled and dipped", "It flew over the ocean", "It broke in two"],
                    correctIndex: 0
                ),
                StoryQuestion(
                    question: "What did they plan to do next?",
                    choices: ["Buy a boat", "Make a blue kite", "Plant a tree"],
                    correctIndex: 1
                )
            ]
        ),
        ReadAlongStory(
            id: "moon_bakery",
            title: "The Moon Bakery",
            emoji: "🌙",
            accentHex: "7C5CBF",
            sentences: [
                "On the moon, there was a tiny bakery with a silver roof.",
                "Its windows glowed warmly in the quiet gray night.",
                "Baker Luna made star-shaped cookies every night.",
                "The cookies sparkled with sugar and cinnamon.",
                "She also baked round moon rolls and comet cupcakes.",
                "The sweet smell drifted past craters and moon rocks.",
                "A little astronaut knocked on the bakery door.",
                "He had traveled a very long way from Earth.",
                "Luna gave him a warm cookie and a cup of moon milk.",
                "He smiled and said, this is the best bakery in the universe.",
                "Luna packed three extra cookies for his trip home.",
                "The astronaut waved from his rocket, and Luna waved back."
            ],
            questions: [
                StoryQuestion(
                    question: "Where was the tiny bakery?",
                    choices: ["On the moon", "On a mountain", "Under the sea"],
                    correctIndex: 0
                ),
                StoryQuestion(
                    question: "What shape were Baker Luna's cookies?",
                    choices: ["Hearts", "Stars", "Circles"],
                    correctIndex: 1
                ),
                StoryQuestion(
                    question: "Who knocked on the bakery door?",
                    choices: ["A little astronaut", "A baker", "A moon rabbit"],
                    correctIndex: 0
                ),
                StoryQuestion(
                    question: "What did Luna give the astronaut for his trip home?",
                    choices: ["A silver roof", "Three extra cookies", "A cup of cinnamon"],
                    correctIndex: 1
                )
            ]
        ),
        ReadAlongStory(
            id: "lost_umbrella",
            title: "The Lost Umbrella",
            emoji: "☂️",
            accentHex: "4A7EC7",
            sentences: [
                "Dark clouds gathered over the school.",
                "The wind pushed the leaves across the playground.",
                "Rain began to fall, drop by drop.",
                "Sara opened her bag, but her umbrella was missing.",
                "She looked under her desk and behind the door.",
                "The umbrella was nowhere to be found.",
                "Her friend Priya shared her big yellow umbrella.",
                "They walked home together, splashing in puddles.",
                "They counted the puddles and laughed at every splash.",
                "At Sara's gate, Priya shook the raindrops off the umbrella.",
                "Sara said, thank you for being a kind friend.",
                "The next day, Sara brought Priya a drawing of a yellow umbrella."
            ],
            questions: [
                StoryQuestion(
                    question: "What was missing from Sara's bag?",
                    choices: ["Her lunch", "Her umbrella", "Her book"],
                    correctIndex: 1
                ),
                StoryQuestion(
                    question: "Where did Sara look for it?",
                    choices: ["Under her desk and behind the door", "In the garden", "On the bus"],
                    correctIndex: 0
                ),
                StoryQuestion(
                    question: "How did Sara stay dry?",
                    choices: ["She ran very fast", "The rain stopped", "Priya shared her umbrella"],
                    correctIndex: 2
                ),
                StoryQuestion(
                    question: "What did Sara bring Priya the next day?",
                    choices: ["A yellow umbrella", "A drawing of a yellow umbrella", "A pair of boots"],
                    correctIndex: 1
                )
            ]
        ),
        ReadAlongStory(
            id: "painting_elephant",
            title: "The Painting Elephant",
            emoji: "🐘",
            accentHex: "D45E8A",
            sentences: [
                "Ella the elephant loved colors more than anything.",
                "She kept buckets of paint in every shade she could find.",
                "She dipped her trunk into a bucket of blue paint.",
                "With one big spray, she painted the sky on a wall.",
                "Then she added a golden sun and purple flowers.",
                "She painted green hills and a winding silver river.",
                "A parrot landed nearby and asked for a portrait.",
                "Ella painted the parrot with bright red and teal feathers.",
                "All the animals came to see her beautiful mural.",
                "The monkeys clapped, and the giraffe nodded with delight.",
                "Ella smiled and painted a rainbow over the top.",
                "From that day, every animal brought Ella a new color to try."
            ],
            questions: [
                StoryQuestion(
                    question: "What did Ella paint first?",
                    choices: ["The sky", "A rainbow", "Purple flowers"],
                    correctIndex: 0
                ),
                StoryQuestion(
                    question: "What did Ella use to paint?",
                    choices: ["A big brush", "Her trunk", "Her feet"],
                    correctIndex: 1
                ),
                StoryQuestion(
                    question: "Who asked Ella for a portrait?",
                    choices: ["A giraffe", "A monkey", "A parrot"],
                    correctIndex: 2
                ),
                StoryQuestion(
                    question: "How did the story end?",
                    choices: ["The animals brought Ella new colors", "The mural washed away", "Ella stopped painting"],
                    correctIndex: 0
                )
            ]
        ),
        ReadAlongStory(
            id: "train_to_mountains",
            title: "Train to the Mountains",
            emoji: "🚂",
            accentHex: "E09132",
            sentences: [
                "The little train climbed slowly up the mountain.",
                "Its red cars rattled happily behind the engine.",
                "Clickety-clack went the wheels on the track.",
                "Outside the window, pine trees waved in the wind.",
                "The conductor punched tickets and told mountain stories.",
                "A river sparkled far below the bridge.",
                "Goats watched the train from a rocky ledge.",
                "The air grew cooler as the train climbed higher.",
                "At the top, snow covered the ground like a white blanket.",
                "Everyone drank hot chocolate and watched the sunset.",
                "The sky turned pink, then purple, then deep blue.",
                "The little train rested under the stars, ready for tomorrow."
            ],
            questions: [
                StoryQuestion(
                    question: "Where was the little train going?",
                    choices: ["To the beach", "Up the mountain", "Through a desert"],
                    correctIndex: 1
                ),
                StoryQuestion(
                    question: "What did the conductor do?",
                    choices: ["Punched tickets and told stories", "Drove a bus", "Painted the train"],
                    correctIndex: 0
                ),
                StoryQuestion(
                    question: "What watched the train from a rocky ledge?",
                    choices: ["Penguins", "Goats", "Horses"],
                    correctIndex: 1
                ),
                StoryQuestion(
                    question: "What did everyone drink at the top?",
                    choices: ["Orange juice", "Lemonade", "Hot chocolate"],
                    correctIndex: 2
                )
            ]
        ),
        ReadAlongStory(
            id: "kind_gardener",
            title: "The Kind Gardener",
            emoji: "🌻",
            accentHex: "3B9E78",
            sentences: [
                "Old Mr. Rao grew tomatoes, beans, and marigolds.",
                "His garden was the brightest corner of the street.",
                "Every evening, he shared vegetables with his neighbors.",
                "He always saved the sweetest tomatoes for the children.",
                "One summer, the rain did not come for many days.",
                "The soil turned dry, and the leaves began to droop.",
                "Mr. Rao looked at his garden and sighed.",
                "The neighbors carried buckets of water to his garden.",
                "They took turns watering in the cool of the evening.",
                "Soon the plants were green and happy again.",
                "Mr. Rao said, kindness grows the best garden of all.",
                "That autumn, everyone shared a big harvest dinner together."
            ],
            questions: [
                StoryQuestion(
                    question: "What did Mr. Rao grow?",
                    choices: ["Apples and pears", "Tomatoes, beans, and marigolds", "Only roses"],
                    correctIndex: 1
                ),
                StoryQuestion(
                    question: "Why did the leaves begin to droop?",
                    choices: ["The rain did not come", "Too many bees visited", "The wind blew them away"],
                    correctIndex: 0
                ),
                StoryQuestion(
                    question: "How did the neighbors help Mr. Rao?",
                    choices: ["They built a fence", "They planted flowers", "They carried water"],
                    correctIndex: 2
                ),
                StoryQuestion(
                    question: "How did the story end?",
                    choices: ["With a shared harvest dinner", "With a big storm", "Mr. Rao moved away"],
                    correctIndex: 0
                )
            ]
        ),
        ReadAlongStory(
            id: "dancing_stars",
            title: "The Dancing Stars",
            emoji: "⭐",
            accentHex: "7C5CBF",
            sentences: [
                "High above the quiet town, the stars began to twinkle.",
                "One small star wished she could dance.",
                "She watched the clouds drift by like slow white boats.",
                "The moon played a soft, slow song.",
                "The little star twirled and sparkled with joy.",
                "At first she wobbled, but she kept on trying.",
                "Soon all the stars were dancing across the sky.",
                "They spun in circles and traced silver ribbons of light.",
                "The moon laughed and played a little faster.",
                "Down below, a child whispered, look at the dancing stars.",
                "The child made a wish and smiled at the sky.",
                "And the little star danced until the morning light."
            ],
            questions: [
                StoryQuestion(
                    question: "What did the small star wish?",
                    choices: ["To fall to Earth", "To dance", "To hide behind a cloud"],
                    correctIndex: 1
                ),
                StoryQuestion(
                    question: "Who played the song for the stars?",
                    choices: ["The sun", "The wind", "The moon"],
                    correctIndex: 2
                ),
                StoryQuestion(
                    question: "What happened when the little star first twirled?",
                    choices: ["She wobbled but kept trying", "She stopped at once", "She went to sleep"],
                    correctIndex: 0
                ),
                StoryQuestion(
                    question: "What did the child do down below?",
                    choices: ["Closed the curtains", "Made a wish and smiled", "Sang a song"],
                    correctIndex: 1
                )
            ]
        ),
        ReadAlongStory(
            id: "birthday_picnic",
            title: "The Birthday Picnic",
            emoji: "🧺",
            accentHex: "E86A5E",
            sentences: [
                "Today was Grandma's birthday, and the sun was shining.",
                "The family carried baskets and balloons to the park.",
                "The family spread a big blanket under a mango tree.",
                "There were sandwiches, sweet mangoes, and lemonade.",
                "Grandma wore a flower crown that the children had made.",
                "Everyone told their favorite story about Grandma.",
                "Grandma blew out the candles on her cake.",
                "Everyone sang and clapped with big smiles.",
                "Grandma shared the first slice of cake with everyone.",
                "A gentle breeze carried the smell of mangoes everywhere.",
                "Grandma said, this is the happiest birthday ever.",
                "On the way home, she carried a balloon and hummed a tune."
            ],
            questions: [
                StoryQuestion(
                    question: "Whose birthday was it?",
                    choices: ["Grandma's", "A child's", "A neighbor's"],
                    correctIndex: 0
                ),
                StoryQuestion(
                    question: "Where did the family have the picnic?",
                    choices: ["At the beach", "Under a mango tree", "In a restaurant"],
                    correctIndex: 1
                ),
                StoryQuestion(
                    question: "What did the children make for Grandma?",
                    choices: ["A flower crown", "A paper boat", "A birthday card only"],
                    correctIndex: 0
                ),
                StoryQuestion(
                    question: "How did Grandma feel at the end?",
                    choices: ["Tired and quiet", "It was her happiest birthday ever", "She wanted to go home early"],
                    correctIndex: 1
                )
            ]
        ),
        ReadAlongStory(
            id: "lighthouse_cat",
            title: "The Lighthouse Cat",
            emoji: "🐱",
            accentHex: "2A9D8F",
            sentences: [
                "On a rocky island stood a tall lighthouse with red stripes.",
                "Every evening, Keeper Tomas lit the great lamp at the top.",
                "His cat, Biscuit, climbed the winding stairs beside him.",
                "Biscuit watched the waves roll in from far away.",
                "One stormy night, the wind howled around the tower.",
                "Rain hammered the windows, and the sea turned white with foam.",
                "A small fishing boat blinked its light in the dark.",
                "Tomas kept the lamp turning so the boat could find its way.",
                "Biscuit sat by the window, calm and brave, all night long.",
                "By morning, the storm had passed and the sky was clear.",
                "The fishing boat sailed safely into the harbor.",
                "Tomas gave Biscuit a saucer of milk and said, well done, partner."
            ],
            questions: [
                StoryQuestion(
                    question: "Where did Tomas and Biscuit live?",
                    choices: ["In a lighthouse on a rocky island", "In a house in the city", "On a fishing boat"],
                    correctIndex: 0
                ),
                StoryQuestion(
                    question: "What did Tomas light every evening?",
                    choices: ["A candle", "The great lamp", "A campfire"],
                    correctIndex: 1
                ),
                StoryQuestion(
                    question: "Why did Tomas keep the lamp turning during the storm?",
                    choices: ["To warm the tower", "So the boat could find its way", "To wake up Biscuit"],
                    correctIndex: 1
                ),
                StoryQuestion(
                    question: "How did the story end?",
                    choices: ["The boat sailed safely into the harbor", "The storm lasted all week", "Biscuit hid under the bed"],
                    correctIndex: 0
                )
            ]
        ),
        ReadAlongStory(
            id: "treehouse_library",
            title: "The Treehouse Library",
            emoji: "🌳",
            accentHex: "E09132",
            sentences: [
                "Nina loved books almost as much as she loved climbing trees.",
                "One spring morning, she had a wonderful idea.",
                "She would build a library in the big oak tree.",
                "Her grandfather helped her hammer boards for the floor.",
                "They added a little roof, a round window, and a rope ladder.",
                "Nina painted the door bright teal and hung a wooden sign.",
                "She carried up picture books, storybooks, and a book about birds.",
                "Her friends climbed up one by one to read in the branches.",
                "They took turns reading aloud while the leaves rustled overhead.",
                "A squirrel peeked in, as if it wanted a story too.",
                "Nina made a rule: every visitor leaves a book and borrows a book.",
                "By summer, the treehouse library had more books than ever."
            ],
            questions: [
                StoryQuestion(
                    question: "What did Nina love almost as much as climbing trees?",
                    choices: ["Painting", "Books", "Baking"],
                    correctIndex: 1
                ),
                StoryQuestion(
                    question: "Who helped Nina build the treehouse?",
                    choices: ["Her grandfather", "Her teacher", "Her neighbor"],
                    correctIndex: 0
                ),
                StoryQuestion(
                    question: "What color did Nina paint the door?",
                    choices: ["Red", "Bright teal", "Yellow"],
                    correctIndex: 1
                ),
                StoryQuestion(
                    question: "What was Nina's library rule?",
                    choices: ["No talking in the treehouse", "Every visitor leaves a book and borrows a book", "Only one book at a time"],
                    correctIndex: 1
                )
            ]
        )
    ]
}
