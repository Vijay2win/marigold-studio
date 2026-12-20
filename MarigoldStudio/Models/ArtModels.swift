import Foundation

struct SavedArtwork: Identifiable, Codable, Equatable {
    let id: UUID
    let title: String
    let captionSentence: String
    let templateName: String
    let imageFilename: String
    let createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        captionSentence: String,
        templateName: String,
        imageFilename: String,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.captionSentence = captionSentence
        self.templateName = templateName
        self.imageFilename = imageFilename
        self.createdAt = createdAt
    }
}

enum ColoringTemplate: String, CaseIterable, Identifiable {
    case blank
    case mandala
    case butterfly
    case stainedGlass
    case oceanWaves
    case mountainSunset
    case cozyCat
    case spacePlanets
    case geometricQuilt
    case rainbow
    case flowerGarden
    case tropicalFish
    case cozyHouse
    case rocketShip
    case iceCream

    var id: String { rawValue }

    var title: String {
        switch self {
        case .blank: return "Blank Canvas"
        case .mandala: return "Mandala Flower"
        case .butterfly: return "Butterfly"
        case .stainedGlass: return "Stained Glass"
        case .oceanWaves: return "Ocean Waves"
        case .mountainSunset: return "Mountain Sunset"
        case .cozyCat: return "Cozy Cat"
        case .spacePlanets: return "Space Planets"
        case .geometricQuilt: return "Pattern Quilt"
        case .rainbow: return "Rainbow Sky"
        case .flowerGarden: return "Flower Garden"
        case .tropicalFish: return "Tropical Fish"
        case .cozyHouse: return "Cozy House"
        case .rocketShip: return "Rocket Ship"
        case .iceCream: return "Ice Cream Sundae"
        }
    }

    var icon: String {
        switch self {
        case .blank: return "sparkles.rectangle.stack"
        case .mandala: return "sun.max"
        case .butterfly: return "ladybug"
        case .stainedGlass: return "square.grid.3x3"
        case .oceanWaves: return "water.waves"
        case .mountainSunset: return "mountain.2"
        case .cozyCat: return "cat"
        case .spacePlanets: return "moon.stars"
        case .geometricQuilt: return "diamond"
        case .rainbow: return "rainbow"
        case .flowerGarden: return "camera.macro"
        case .tropicalFish: return "fish"
        case .cozyHouse: return "house"
        case .rocketShip: return "paperplane"
        case .iceCream: return "birthday.cake"
        }
    }

    var emoji: String {
        switch self {
        case .blank: return "🎨"
        case .mandala: return "🌸"
        case .butterfly: return "🦋"
        case .stainedGlass: return "🪟"
        case .oceanWaves: return "🌊"
        case .mountainSunset: return "🏔️"
        case .cozyCat: return "🐱"
        case .spacePlanets: return "🪐"
        case .geometricQuilt: return "🧩"
        case .rainbow: return "🌈"
        case .flowerGarden: return "🌻"
        case .tropicalFish: return "🐠"
        case .cozyHouse: return "🏠"
        case .rocketShip: return "🚀"
        case .iceCream: return "🍦"
        }
    }
}

enum ArtIdeaLibrary {
    /// Wrap-safe prompt lookup for any index (negative or past the end).
    static func prompt(at index: Int) -> String {
        let count = prompts.count
        return prompts[((index % count) + count) % count]
    }

    static let prompts: [String] = [
        "Paint a magical garden with your favorite colors.",
        "Paint a cozy rainy day window with soft blue raindrops.",
        "Paint a rainbow butterfly flying over tall flowers.",
        "Paint a peaceful sunset with glowing orange and purple clouds.",
        "Paint a happy cat sitting on a colorful rug.",
        "Paint an underwater reef with swirling teal waves.",
        "Paint a starry night sky with shimmering planets.",
        "Paint a stained glass pattern using three warm colors and three cool colors.",
        "Paint a bouquet of flowers for someone you love.",
        "Paint a sunny beach with gentle waves and golden sand.",
        "Paint a mandala using a repeating pattern of colors.",
        "Paint a cozy treehouse hidden inside green leaves.",
        "Paint a rainbow arching over rolling green hills.",
        "Paint a garden of tall sunflowers facing the sun.",
        "Paint a tropical fish with stripes and bubbles.",
        "Paint a cozy house with a red roof and a garden path.",
        "Paint a rocket ship flying past the moon and stars.",
        "Paint a giant ice cream sundae with three scoops.",
        "Paint a friendly dragon with rainbow wings.",
        "Paint a lighthouse shining over gentle night waves.",
        "Paint a hot air balloon floating over tiny houses.",
        "Paint a peacock showing its beautiful feather tail.",
        "Paint a snowy village with warm glowing windows.",
        "Paint a mermaid castle under the sea.",
        "Paint a picnic blanket under a big shady tree.",
        "Paint a carousel with horses and bright lights.",
        "Paint a waterfall between two green mountains.",
        "Paint a baby elephant playing in the rain.",
        "Paint a kite festival with kites of every color.",
        "Paint a pumpkin patch on a crisp autumn day.",
        "Paint a campfire under a sky full of stars.",
        "Paint a train crossing a bridge over a river.",
        "Paint a birthday cake with candles and sprinkles.",
        "Paint a field of lavender under a purple sunset.",
        "Paint a snowman family with scarves and hats.",
        "Paint a magical castle on a cloud with rainbow flags."
    ]

    static let captionStarters: [String] = [
        "I painted a ",
        "This is my ",
        "I used bright colors to draw ",
        "My picture shows ",
        "I love how this ",
        "The colors in my picture are ",
        "I feel happy when I look at ",
        "My favorite part is ",
        "I worked hard on "
    ]
}
