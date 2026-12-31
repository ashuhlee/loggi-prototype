import FoundationModels

/// The foods that have a drawing. Each one has a folder in Assets with the whole drawing
/// ("broth/whole") and its separate parts ("broth/egg").
@Generable
enum Food: String, CaseIterable, Identifiable {
	case broth, friedEgg, pancakes, taco, drink, fruit, plate

	var id: String { rawValue }

	var name: String {
		switch self {
		case .broth: "Broth"
		case .friedEgg: "Fried egg"
		case .pancakes: "Pancakes"
		case .taco: "Taco"
		case .drink: "Drink"
		case .fruit: "Fruit"
		case .plate: "Plate"
		}
	}
}
