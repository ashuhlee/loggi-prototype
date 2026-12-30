import Foundation

/// The meals in the menu at the top of Type it and Look right?.
enum Meal: String, CaseIterable, Identifiable {
	case breakfast, lunch, dinner, snack

	var id: Self { self }
	var name: String { rawValue.capitalized }

	var icon: String {
		switch self {
		case .breakfast: "sunrise.fill"
		case .lunch: "sun.max.fill"
		case .dinner: "moon.stars.fill"
		case .snack: "carrot.fill"
		}
	}
}
