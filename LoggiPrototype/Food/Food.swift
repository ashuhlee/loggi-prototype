import SwiftUI

/// The foods that have a drawing. Each one has a folder in Assets with the whole drawing
/// ("broth/whole") and its separate parts ("broth/egg").
enum Food: String, CaseIterable, Identifiable {
    case broth, friedEgg, pancakes, taco, drink, fruit

    var id: String { rawValue }

    var name: String {
        switch self {
        case .broth: "Broth"
        case .friedEgg: "Fried egg"
        case .pancakes: "Pancakes"
        case .taco: "Taco"
        case .drink: "Drink"
        case .fruit: "Fruit"
        }
    }

    var tile: Color {
        switch self {
        case .broth: .brandPink
        case .friedEgg: .tileLime
        case .pancakes: .brandLilac
        case .taco: .quiet
        case .drink: .tilePeach
        case .fruit: .tileBlue
        }
    }

    /// Where the middle of the drawing sits on the 392 x 101 estimate card, from the Figma component.
    var place: Place {
        switch self {
        case .broth: Place(size: 163, x: 325.5, y: 83.3)
        case .friedEgg: Place(size: 219.1, x: 321.3, y: 88.3)
        case .pancakes: Place(size: 141, x: 324.5, y: 104.5) // 13 lower than Figma, so the butter shows below the tag
        case .taco: Place(size: 157, x: 331.5, y: 93.5)
        case .drink: Place(size: 184.3, x: 321, y: 102.2)
        case .fruit: Place(size: 184.3, x: 285, y: 51.3, turn: 12)
        }
    }

    /// Cherries hang from a stem, so they drop in from the top. Everything else pops up from the bottom.
    var hangs: Bool { self == .fruit }

    struct Place {
        var size, x, y: CGFloat
        var turn = 0.0
    }
}
