import Foundation

/// What the logging sheet opens with.
struct MealToLog: Identifiable {
	let id = UUID()
	let way: Way
	let food: Food?
	var extraWait = 0.0
}
