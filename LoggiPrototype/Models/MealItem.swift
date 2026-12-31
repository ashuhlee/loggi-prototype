import SwiftUI

/// One food on Look right?, like two eggs.
struct MealItem: Identifiable, Equatable {
	let id = UUID()

	var name: String
	var emoji: String
	var tile: Color
	var caloriesEach: Int?
	var count: Int
	var isEstimating = false
	var drawing = Food.plate

	var calories: Int { isEstimating ? 0 : (caloriesEach ?? 0) * count }

	var detail: String {
		count > 1
			? "\(calories) kcal, \(caloriesEach ?? 0) each" : "\(calories) kcal"
	}

	// MARK: Made-up items

	static let typed = "Two eggs on toast and an oat latte with whipped cream"

	static let sample = [
		MealItem(
			name: "Eggs",
			emoji: "🥚",
			tile: .tileBlue,
			caloriesEach: 75,
			count: 2
		),
		MealItem(
			name: "Toast",
			emoji: "🍞",
			tile: .brandLilac,
			caloriesEach: 90,
			count: 2
		),
		MealItem(
			name: "Oat latte",
			emoji: "☕️",
			tile: .tileLime,
			caloriesEach: 190,
			count: 1
		),
		MealItem(
			name: "Whipped cream",
			emoji: "🍦",
			tile: .quiet,
			caloriesEach: 80,
			count: 1
		),
	]

	/// What Add item starts with, like in Figma.
	static var new: MealItem {
		MealItem(name: "Pancakes", emoji: "🥞", tile: .tilePeach, count: 1)
	}

	// MARK: Colors

	/// The colors to pick from.
	static let tiles: [(name: String, color: Color)] = [
		("Pink", .brandPink), ("Lilac", .brandLilac), ("Peach", .tilePeach),
		("Lime", .tileLime), ("Sky", .tileBlue),
	]
}

	/// Turns a food from the model into one for the list.
extension MealItem {
	init(_ food: FoundFood) {
		self.init(
			name: food.name,
			emoji: food.emoji,
			tile: MealItem.tiles.randomElement()?.color ?? .tileBlue,
			caloriesEach: food.caloriesEach,
			count: food.count,
			drawing: food.drawing
		)
	}
}
