import SwiftUI

/// The logic behind "Enter it manually": what's allowed in the calories box, and what Save says.
@Observable final class EnterTotalViewModel {
	/// Only digits. Empty means no calories.
	var calories: String
	var words: String

	/// Until the number is changed.
	private var isEstimate = true

	/// Starts with the estimate, so there's something to correct.
	init(total: Int, words: String) {
		self.calories = total > 0 ? "\(total)" : ""
		self.words = words
	}

	// MARK: The Save button

	var hasCalories: Bool { !calories.isEmpty }

	private var hasWords: Bool {
		!words.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
	}

	var canSave: Bool { hasCalories || hasWords }

	func saveTitle(for meal: Meal) -> String {
		!hasCalories && hasWords
			? "Save without calories" : "Save \(meal.rawValue)"
	}

	// MARK: Typing

	/// Keeps up to four digits, without zeros in front. Pasted words don't get in.
	/// The first number typed replaces the estimate, so nobody has to delete it first.
	func tidy(from old: String, to new: String) {
		var typed = new[...]

		// Only what was just typed, not the estimate that was there
		if isEstimate, new.count > old.count {
			if new.hasPrefix(old) {
				typed = new.dropFirst(old.count)
			} else if new.hasSuffix(old) {
				typed = new.dropLast(old.count)
			}
		}

		isEstimate = false

		// Leaves out letters, and zeros in front
		let digits = String(
			typed.filter { $0.isASCII && $0.isNumber }.drop { $0 == "0" }.prefix(4)
		)

		if digits != new { calories = digits }
	}
}
