import SwiftUI

/// The logic behind Today: which food was tapped, and how it gets logged.
@Observable final class TodayViewModel {
	/// What the sheet opens with. Empty means it's closed.
	var logging: MealToLog?

	// MARK: The switch

	static let offline = "Offline"

	let ways = Way.allCases.map(\.rawValue) + [offline]
	var way = Way.typeIt.rawValue

	/// Makes every photo take 6 seconds longer, to see the egg loader.
	var hasSlowPhotos = false
	var showsSlowPhotos: Bool { way == Way.snapIt.rawValue }

	// MARK: The meal

	var meal = Meal.breakfast

	/// The food that was tapped, for "Type it instead".
	private var tapped = Food.broth
	var needsConnection = false

	// MARK: Actions (what happens)

	func open(_ food: Food) {
		meal = .breakfast
		tapped = food

		if way == Self.offline {
			needsConnection = true
			return
		}

		logging = MealToLog(
			way: Way(rawValue: way) ?? .typeIt,
			food: food,
			extraWait: hasSlowPhotos ? 6 : 0
		)
	}

	func typeInstead() {
		logging = MealToLog(way: .typeIt, food: tapped)
	}

	func closeSheet() {
		logging = nil
	}
}
