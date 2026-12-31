import FoundationModels
import UIKit

enum Estimator {

	static func foods(in words: String) async throws -> [FoundFood] {
		let session = LanguageModelSession(
			instructions:
				"""
				List each food and drink on its own, with how many there are.
				Two eggs on toast is eggs, 2, and toast, 1.
				"""
		)
		let answer = try await session.respond(
			to: words,
			generating: [FoundFood].self
		)
		return answer.content
	}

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
