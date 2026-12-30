import UIKit

/// Stands in for Google Gemini. Nothing is really estimated, it only takes about as long.
/// In Loggi, this is the one place that has to change.
enum Estimator {
	/// "Estimate meal" on Type it.
	static func readWords() async {
		try? await Task.sleep(for: .seconds(1))
	}

	/// "Estimate this plate" on Snap it. False when there's no food in the photo.
	static func findsFood(in photo: UIImage) async -> Bool {
		// Looks for food while the pretend estimate runs
		async let hasFood = photo.hasFood()
		try? await Task.sleep(for: .seconds(1.2))
		return await hasFood
	}

	/// The calories of one food that was added or renamed. Always the same.
	static func calories(for item: MealItem) async -> Int {
		try? await Task.sleep(for: .seconds(2))
		return 150
	}
}
