import SwiftUI

enum PixelColor: Int, CaseIterable, Identifiable {
    case empty = 0
    case coral = 1
    case yellow = 2
    case blue = 3
    case mint = 4
    case lavender = 5
    case orange = 6
    case pink = 7
    case brown = 8

    var id: Int { rawValue }

    var name: String {
        switch self {
        case .empty: return "Eraser"
        case .coral: return "Coral"
        case .yellow: return "Sunny"
        case .blue: return "Ocean"
        case .mint: return "Mint"
        case .lavender: return "Lavender"
        case .orange: return "Peach"
        case .pink: return "Pink"
        case .brown: return "Brown"
        }
    }

    var color: Color {
        switch self {
        case .empty: return .white
        case .coral: return Color(hex: "EA5C58")
        case .yellow: return Color(hex: "F5C842")
        case .blue: return Color(hex: "4A8AD4")
        case .mint: return Color(hex: "45B084")
        case .lavender: return Color(hex: "8B6CD1")
        case .orange: return Color(hex: "F08A43")
        case .pink: return Color(hex: "EC74A8")
        case .brown: return Color(hex: "8C6148")
        }
    }

    static var paintPalette: [PixelColor] {
        allCases.filter { $0 != .empty }
    }
}

struct PixelArtTemplate: Identifiable, Equatable {
    let id: String
    let title: String
    let emoji: String
    let size: Int
    let grid: [[Int]]

    var filledCount: Int {
        grid.flatMap { $0 }.filter { $0 != 0 }.count
    }
}

enum PixelArtLibrary {
    static let templates: [PixelArtTemplate] = [
        PixelArtTemplate(
            id: "heart",
            title: "Sweet Heart",
            emoji: "❤️",
            size: 8,
            grid: [
                [0, 0, 0, 0, 0, 0, 0, 0],
                [0, 1, 1, 0, 0, 1, 1, 0],
                [1, 1, 7, 1, 1, 1, 1, 1],
                [1, 1, 1, 1, 1, 1, 1, 1],
                [0, 1, 1, 1, 1, 1, 1, 0],
                [0, 0, 1, 1, 1, 1, 0, 0],
                [0, 0, 0, 1, 1, 0, 0, 0],
                [0, 0, 0, 0, 0, 0, 0, 0]
            ]
        ),
        PixelArtTemplate(
            id: "rainbow",
            title: "Rainbow Arc",
            emoji: "🌈",
            size: 8,
            grid: [
                [0, 0, 1, 1, 1, 1, 0, 0],
                [0, 1, 6, 6, 6, 6, 1, 0],
                [1, 6, 2, 2, 2, 2, 6, 1],
                [1, 2, 4, 4, 4, 4, 2, 1],
                [1, 4, 3, 3, 3, 3, 4, 1],
                [1, 3, 5, 5, 5, 5, 3, 1],
                [0, 0, 0, 0, 0, 0, 0, 0],
                [0, 0, 0, 0, 0, 0, 0, 0]
            ]
        ),
        PixelArtTemplate(
            id: "butterfly",
            title: "Butterfly",
            emoji: "🦋",
            size: 8,
            grid: [
                [0, 0, 5, 0, 0, 5, 0, 0],
                [5, 5, 7, 8, 8, 7, 5, 5],
                [5, 2, 7, 8, 8, 7, 2, 5],
                [0, 5, 5, 8, 8, 5, 5, 0],
                [0, 3, 7, 8, 8, 7, 3, 0],
                [3, 3, 2, 8, 8, 2, 3, 3],
                [0, 3, 3, 0, 0, 3, 3, 0],
                [0, 0, 0, 0, 0, 0, 0, 0]
            ]
        ),
        PixelArtTemplate(
            id: "flower",
            title: "Garden Flower",
            emoji: "🌸",
            size: 8,
            grid: [
                [0, 0, 7, 7, 7, 7, 0, 0],
                [0, 7, 7, 2, 2, 7, 7, 0],
                [0, 7, 2, 2, 2, 2, 7, 0],
                [0, 0, 7, 2, 2, 7, 0, 0],
                [0, 0, 0, 4, 4, 0, 0, 0],
                [0, 4, 4, 4, 4, 4, 0, 0],
                [0, 0, 0, 4, 4, 0, 0, 0],
                [0, 0, 0, 4, 4, 0, 0, 0]
            ]
        ),
        PixelArtTemplate(
            id: "cupcake",
            title: "Cupcake",
            emoji: "🧁",
            size: 8,
            grid: [
                [0, 0, 0, 1, 1, 0, 0, 0],
                [0, 0, 7, 7, 7, 7, 0, 0],
                [0, 7, 7, 2, 7, 7, 7, 0],
                [0, 7, 7, 7, 7, 3, 7, 0],
                [0, 8, 6, 8, 6, 8, 6, 0],
                [0, 0, 8, 6, 8, 6, 0, 0],
                [0, 0, 8, 6, 8, 6, 0, 0],
                [0, 0, 0, 8, 8, 0, 0, 0]
            ]
        ),
        PixelArtTemplate(
            id: "star",
            title: "Sunny Star",
            emoji: "⭐",
            size: 8,
            grid: [
                [0, 0, 0, 2, 2, 0, 0, 0],
                [0, 0, 2, 2, 2, 2, 0, 0],
                [2, 2, 2, 2, 2, 2, 2, 2],
                [0, 2, 2, 6, 6, 2, 2, 0],
                [0, 0, 2, 2, 2, 2, 0, 0],
                [0, 2, 2, 0, 0, 2, 2, 0],
                [2, 2, 0, 0, 0, 0, 2, 2],
                [0, 0, 0, 0, 0, 0, 0, 0]
            ]
        ),
        PixelArtTemplate(
            id: "cat",
            title: "Cozy Cat",
            emoji: "🐱",
            size: 8,
            grid: [
                [0, 6, 0, 0, 0, 0, 6, 0],
                [0, 6, 6, 0, 0, 6, 6, 0],
                [0, 6, 6, 6, 6, 6, 6, 0],
                [0, 6, 3, 6, 6, 3, 6, 0],
                [0, 6, 6, 7, 7, 6, 6, 0],
                [0, 0, 6, 6, 6, 6, 0, 0],
                [0, 0, 6, 6, 6, 6, 6, 0],
                [0, 0, 0, 6, 6, 0, 6, 0]
            ]
        ),
        PixelArtTemplate(
            id: "tree",
            title: "Pine Tree",
            emoji: "🌲",
            size: 8,
            grid: [
                [0, 0, 0, 2, 2, 0, 0, 0],
                [0, 0, 4, 4, 4, 4, 0, 0],
                [0, 0, 4, 1, 4, 4, 0, 0],
                [0, 4, 4, 4, 4, 3, 4, 0],
                [0, 4, 4, 4, 4, 4, 4, 0],
                [4, 4, 7, 4, 4, 4, 4, 4],
                [0, 0, 0, 8, 8, 0, 0, 0],
                [0, 0, 0, 8, 8, 0, 0, 0]
            ]
        ),
        PixelArtTemplate(
            id: "mushroom",
            title: "Cute Toadstool",
            emoji: "🍄",
            size: 8,
            grid: [
                [0, 0, 1, 1, 1, 1, 0, 0],
                [0, 1, 2, 1, 1, 1, 1, 0],
                [1, 1, 1, 1, 2, 1, 1, 1],
                [1, 1, 1, 1, 1, 1, 1, 1],
                [0, 0, 6, 6, 6, 6, 0, 0],
                [0, 0, 6, 6, 6, 6, 0, 0],
                [0, 0, 6, 6, 6, 6, 0, 0],
                [0, 4, 4, 4, 4, 4, 4, 0]
            ]
        ),
        PixelArtTemplate(
            id: "crown",
            title: "Royal Crown",
            emoji: "👑",
            size: 8,
            grid: [
                [0, 0, 0, 0, 0, 0, 0, 0],
                [2, 0, 0, 2, 2, 0, 0, 2],
                [2, 2, 0, 2, 2, 0, 2, 2],
                [2, 2, 2, 2, 2, 2, 2, 2],
                [2, 1, 2, 3, 5, 2, 1, 2],
                [2, 2, 2, 2, 2, 2, 2, 2],
                [6, 6, 6, 6, 6, 6, 6, 6],
                [0, 0, 0, 0, 0, 0, 0, 0]
            ]
        ),
        PixelArtTemplate(
            id: "rocket",
            title: "Rocket Ship",
            emoji: "🚀",
            size: 8,
            grid: [
                [0, 0, 0, 1, 1, 0, 0, 0],
                [0, 0, 1, 7, 7, 1, 0, 0],
                [0, 0, 1, 7, 7, 1, 0, 0],
                [0, 0, 3, 3, 3, 3, 0, 0],
                [0, 6, 3, 3, 3, 3, 6, 0],
                [6, 3, 3, 3, 3, 3, 3, 6],
                [0, 0, 2, 2, 2, 2, 0, 0],
                [0, 0, 0, 2, 2, 0, 0, 0]
            ]
        ),
        PixelArtTemplate(
            id: "fish",
            title: "Tropical Fish",
            emoji: "🐠",
            size: 8,
            grid: [
                [0, 0, 0, 0, 0, 0, 0, 0],
                [0, 0, 6, 6, 0, 0, 0, 0],
                [0, 6, 6, 6, 6, 0, 3, 0],
                [6, 6, 6, 6, 6, 6, 3, 3],
                [6, 7, 6, 6, 6, 6, 0, 3],
                [0, 6, 6, 6, 6, 0, 3, 0],
                [0, 0, 6, 6, 0, 0, 0, 0],
                [0, 0, 0, 0, 0, 0, 0, 0]
            ]
        ),
        PixelArtTemplate(
            id: "house",
            title: "Cozy House",
            emoji: "🏠",
            size: 8,
            grid: [
                [0, 0, 0, 1, 1, 0, 0, 0],
                [0, 0, 1, 1, 1, 1, 0, 0],
                [0, 1, 1, 1, 1, 1, 1, 0],
                [1, 1, 1, 1, 1, 1, 1, 1],
                [0, 2, 2, 2, 2, 2, 2, 0],
                [0, 2, 3, 2, 2, 3, 2, 0],
                [0, 2, 2, 8, 8, 2, 2, 0],
                [0, 2, 2, 8, 8, 2, 2, 0]
            ]
        ),
        PixelArtTemplate(
            id: "sun",
            title: "Happy Sun",
            emoji: "☀️",
            size: 8,
            grid: [
                [2, 0, 0, 2, 2, 0, 0, 2],
                [0, 2, 0, 2, 2, 0, 2, 0],
                [0, 0, 2, 2, 2, 2, 0, 0],
                [2, 2, 7, 2, 2, 7, 2, 2],
                [0, 2, 2, 2, 2, 2, 2, 0],
                [0, 0, 2, 7, 7, 2, 0, 0],
                [0, 2, 0, 2, 2, 0, 2, 0],
                [2, 0, 0, 2, 2, 0, 0, 2]
            ]
        ),
        PixelArtTemplate(
            id: "owl",
            title: "Wise Owl",
            emoji: "🦉",
            size: 8,
            grid: [
                [5, 5, 0, 0, 0, 0, 5, 5],
                [5, 5, 5, 5, 5, 5, 5, 5],
                [5, 2, 2, 5, 5, 2, 2, 5],
                [5, 5, 5, 6, 6, 5, 5, 5],
                [0, 5, 5, 5, 5, 5, 5, 0],
                [0, 5, 7, 7, 7, 7, 5, 0],
                [0, 0, 8, 8, 8, 8, 0, 0],
                [0, 8, 8, 0, 0, 8, 8, 0]
            ]
        ),
        PixelArtTemplate(
            id: "apple",
            title: "Shiny Apple",
            emoji: "🍎",
            size: 8,
            grid: [
                [0, 0, 0, 0, 4, 0, 0, 0],
                [0, 0, 0, 8, 8, 0, 0, 0],
                [0, 0, 1, 1, 1, 1, 0, 0],
                [0, 1, 1, 7, 1, 1, 1, 0],
                [1, 1, 1, 1, 1, 1, 1, 1],
                [1, 1, 1, 1, 1, 1, 1, 1],
                [0, 1, 1, 1, 1, 1, 1, 0],
                [0, 0, 1, 1, 1, 1, 0, 0]
            ]
        ),
        PixelArtTemplate(
            id: "boat",
            title: "Sailboat",
            emoji: "⛵",
            size: 8,
            grid: [
                [0, 0, 0, 0, 7, 0, 0, 0],
                [0, 0, 0, 7, 7, 7, 0, 0],
                [0, 0, 7, 7, 7, 7, 0, 0],
                [0, 7, 7, 7, 7, 7, 7, 0],
                [0, 0, 0, 0, 8, 8, 0, 0],
                [8, 8, 8, 8, 8, 8, 8, 8],
                [0, 8, 8, 8, 8, 8, 8, 0],
                [3, 3, 0, 3, 3, 0, 3, 3]
            ]
        ),
        PixelArtTemplate(
            id: "bee",
            title: "Busy Bee",
            emoji: "🐝",
            size: 8,
            grid: [
                [0, 0, 3, 0, 0, 3, 0, 0],
                [0, 0, 0, 3, 3, 0, 0, 0],
                [0, 2, 2, 2, 2, 2, 2, 0],
                [2, 8, 8, 2, 2, 8, 8, 2],
                [2, 2, 2, 2, 2, 2, 2, 2],
                [2, 8, 8, 2, 2, 8, 8, 2],
                [0, 2, 2, 2, 2, 2, 2, 0],
                [0, 0, 2, 0, 0, 2, 0, 0]
            ]
        ),
        PixelArtTemplate(
            id: "icecream",
            title: "Ice Cream",
            emoji: "🍦",
            size: 8,
            grid: [
                [0, 0, 0, 1, 1, 0, 0, 0],
                [0, 0, 1, 7, 7, 1, 0, 0],
                [0, 7, 7, 7, 7, 7, 7, 0],
                [7, 7, 7, 7, 7, 7, 7, 7],
                [0, 8, 8, 8, 8, 8, 8, 0],
                [0, 0, 8, 8, 8, 8, 0, 0],
                [0, 0, 0, 8, 8, 0, 0, 0],
                [0, 0, 0, 8, 8, 0, 0, 0]
            ]
        ),
        PixelArtTemplate(
            id: "turtle",
            title: "Sea Turtle",
            emoji: "🐢",
            size: 8,
            grid: [
                [0, 0, 0, 0, 0, 0, 0, 0],
                [0, 0, 4, 4, 4, 4, 0, 0],
                [0, 4, 4, 2, 2, 4, 4, 0],
                [4, 4, 2, 2, 2, 2, 4, 4],
                [4, 4, 2, 2, 2, 2, 4, 4],
                [0, 4, 4, 2, 2, 4, 4, 0],
                [4, 0, 4, 4, 4, 4, 0, 4],
                [0, 0, 0, 0, 0, 0, 0, 0]
            ]
        )
    ]
}
