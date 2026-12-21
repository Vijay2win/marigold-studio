import Foundation

/// One coloring page: either a hand-drawn classic template or a
/// detailed generated scene (house, trees, mountains, river, sun...)
/// whose outline is composed from the seed. Generated scenes give
/// 100+ rich pages without shipping downloaded artwork or licensing
/// problems; every page is drawn by SceneOutlineView.
struct ColoringPage: Identifiable, Equatable {
    enum Kind: Equatable {
        case classic(ColoringTemplate)
        case landscape
        case garden
        case ocean
        case animals
        case city
        case space
        case mandala
        case quilt
        case downloadedImage(String)
    }

    let id: String
    let title: String
    let category: String
    let emoji: String
    let kind: Kind
    let seed: Int

    var isBlank: Bool { kind == .classic(.blank) }
}

enum ColoringCatalog {
    static let categories = ["All", "Classics", "Landscapes", "Gardens",
                             "Ocean", "Animals", "City & Home", "Space",
                             "Patterns"]

    static let pages: [ColoringPage] = classics + landscapes + gardens
        + ocean + animals + city + space + patterns

    static func pages(in category: String) -> [ColoringPage] {
        category == "All" ? pages : pages.filter { $0.category == category }
    }

    // MARK: Classics (hand-drawn outlines)

    private static let classics: [ColoringPage] = ColoringTemplate.allCases.map {
        ColoringPage(id: "classic-\($0.rawValue)", title: $0.title,
                     category: "Classics", emoji: $0.emoji,
                     kind: .classic($0), seed: 0)
    }

    // MARK: Generated scenes

    private static func make(_ category: String, _ emoji: String,
                             _ kind: ColoringPage.Kind,
                             _ titles: [String]) -> [ColoringPage] {
        titles.enumerated().map { index, title in
            ColoringPage(id: "\(category)-\(index)", title: title,
                         category: category, emoji: emoji, kind: kind,
                         seed: index * 7919 + category.count * 104729)
        }
    }

    private static let landscapes = make("Landscapes", "🏔️", .landscape, [
        "Mountain Village", "Lakeside Cabin", "Pine Forest Valley",
        "River Between Hills", "Sunrise Over Peaks", "Country Farm Road",
        "Waterfall Gorge", "Meadow and Windmill", "Snowy Mountain Town",
        "Desert Canyon Sunset", "Rolling Green Hills", "Castle on the Hill",
        "Bridge Over the River", "Autumn Forest Path", "Village by the Lake",
        "Highland Sheep Meadow", "Volcano Island View", "Terraced Rice Fields",
        "Cliffside Lighthouse Town", "Cabin in the Woods",
        "Rainbow Valley", "Stone Cottage Lane", "Misty Mountain Lake",
        "Golden Wheat Fields"
    ])

    private static let gardens = make("Gardens", "🌻", .garden, [
        "Marigold Garden", "Rose Archway", "Butterfly Meadow",
        "Sunflower Field", "Garden Pond with Koi", "Tulip Rows",
        "Enchanted Forest Clearing", "Bamboo Grove", "Cherry Blossom Park",
        "Herb Garden Gate", "Lavender Hills", "Mushroom Fairy Village",
        "Bee and Flower Patch", "Lotus Pond", "Vineyard Rows",
        "Cactus Bloom Desert", "Willow by the Stream", "Topiary Maze Garden"
    ])

    private static let ocean = make("Ocean", "🌊", .ocean, [
        "Sailboats at Sunset", "Lighthouse on Rocks", "Coral Reef Friends",
        "Beach Umbrella Day", "Whale and Waves", "Harbor Town",
        "Turtle Cove", "Pirate Ship Cove", "Seashell Shore",
        "Dolphins Jumping", "Underwater Castle", "Fishing Boat Morning",
        "Island Palm Beach", "Octopus Garden", "Wave and Surfer",
        "Mermaid Lagoon"
    ])

    private static let animals = make("Animals", "🦁", .animals, [
        "Elephant Parade", "Giraffe Savanna", "Peacock Garden",
        "Owl in the Oak", "Fox in the Forest", "Panda Bamboo Day",
        "Horse Meadow", "Cat on the Roof", "Dog in the Park",
        "Butterfly and Flowers", "Deer at Dawn", "Penguin Ice Day",
        "Monkey Jungle", "Rabbit Burrow", "Bear Mountain",
        "Flamingo Lagoon", "Koala Eucalyptus", "Lion Sunset"
    ])

    private static let city = make("City & Home", "🏠", .city, [
        "Cozy Street Houses", "Bakery Corner", "Library Steps",
        "Market Square", "Train Station Town", "Treehouse Village",
        "Ice Cream Truck Day", "Schoolhouse Yard", "Bridge City Skyline",
        "Cottage Kitchen Window", "Farmhouse and Barn", "Lighthouse Keeper Home",
        "Bookshop Lane", "Playground Park", "Festival Street Lights",
        "Harbor Houses Row"
    ])

    private static let space = make("Space", "🪐", .space, [
        "Rocket to the Moon", "Planet Parade", "Astronaut Garden",
        "Comet Trail", "Star Observatory", "Alien Village",
        "Saturn Rings", "Moon Landing Party", "Galaxy Swirl",
        "Telescope Hill", "Space Station Window", "Constellation Map"
    ])

    private static let patterns: [ColoringPage] =
        make("Patterns", "🌸", .mandala, [
            "Lotus Mandala", "Sun Mandala", "Peacock Mandala",
            "Star Mandala", "Ocean Mandala", "Flower of Life",
            "Moon Mandala", "Leaf Mandala"
        ]) + make("Patterns", "🧩", .quilt, [
            "Diamond Quilt", "Star Quilt", "Garden Quilt",
            "Ocean Quilt", "Sunset Quilt", "Festival Quilt",
            "Meadow Quilt", "Rainbow Quilt"
        ])
    private static let crayolaArt: [ColoringPage] = [
        ColoringPage(id: "crayola-penguin", title: "Penguin", category: "Animals", emoji: "🐧", kind: .downloadedImage("penguin"), seed: 9001),
        ColoringPage(id: "crayola-flamingo", title: "Flamingo", category: "Animals", emoji: "🦩", kind: .downloadedImage("flamingo"), seed: 9002),
        ColoringPage(id: "crayola-shark", title: "Shark", category: "Animals", emoji: "🦈", kind: .downloadedImage("shark"), seed: 9003),
        ColoringPage(id: "crayola-panda", title: "Panda", category: "Animals", emoji: "🐼", kind: .downloadedImage("panda"), seed: 9004),
        ColoringPage(id: "crayola-foxes", title: "Woodland Foxes", category: "Animals", emoji: "🦊", kind: .downloadedImage("foxes"), seed: 9005),
        ColoringPage(id: "crayola-horses", title: "Horse Friends", category: "Animals", emoji: "🐴", kind: .downloadedImage("horses"), seed: 9006),
        ColoringPage(id: "crayola-pasta", title: "Pasta Night", category: "Food", emoji: "🍝", kind: .downloadedImage("pasta"), seed: 9007),
        ColoringPage(id: "crayola-pbj", title: "PB&J Bike Ride", category: "Food", emoji: "🥪", kind: .downloadedImage("pbj"), seed: 9008),
    ]
    static let allPages: [ColoringPage] = pages + crayolaArt
}
