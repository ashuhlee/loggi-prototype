import FoundationModels

/// The foods that have a drawing. Each one has a folder in Assets with the whole drawing
/// ("broth/whole") and its separate parts ("broth/egg").
@Generable
enum Food: String, CaseIterable, Identifiable {
	case broth, friedEgg, pancakes, taco, drink, fruit, plate
	case toast, salad, sushi, coffee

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
		case .toast: "Toast"
		case .salad: "Salad"
		case .sushi: "Sushi"
		case .coffee: "Coffee"
		}
	}

	/// Drinks only get the card when there's nothing to eat.
	var isDrink: Bool { self == .drink || self == .coffee }
}
