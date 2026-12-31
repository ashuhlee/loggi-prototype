import FoundationModels
import UIKit

enum Estimator {
	
	/// Type it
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
	
	/// Snap it
	@available(iOS 27.0, *)
	static func foods(in photo: UIImage) async throws -> [FoundFood] {
		guard let image = photo.cgImage else { return [] }
		
		let session = LanguageModelSession(
			instructions:
				"""
				List each food and drink you see in the image on its own,
				with how many there are.
				If there's no food or drink in the photo, the list is empty.
				"""
		)
		let answer = try await session.respond(generating: [FoundFood].self) {
			"What food and drink is in this photo?"
			Attachment(image)
		}
		return answer.content.filter { $0.count > 0 && $0.caloriesEach > 0 }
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
