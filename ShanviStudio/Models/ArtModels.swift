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
        }
    }
}

enum ArtIdeaLibrary {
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
        "Paint a cozy treehouse hidden inside green leaves."
    ]

    static let captionStarters: [String] = [
        "I painted a ",
        "This is my ",
        "I used bright colors to draw ",
        "My picture shows ",
        "I love how this "
    ]
}
