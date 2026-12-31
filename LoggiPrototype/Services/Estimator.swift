import FirebaseAILogic
import FoundationModels
import UIKit

enum Estimator {
	// runs on the internet, any device
	private static let gemini = FirebaseAI.firebaseAI(
		backend:
			.googleAI()
	).geminiLanguageModel(name: "gemini-3.5-flash-lite")

	// runs on-device, no internet needed
	private static let apple = SystemLanguageModel.default

	private static func answer(
		from model: some LanguageModel,
		to question: Prompt,
		rules: String
	)
		async throws -> [FoundFood]
	{
		let session = LanguageModelSession(model: model, instructions: rules)
		let answer = try await session.respond(
			to: question,
			generating: [FoundFood].self
		)
		return answer.content
	}

	private static func ask(_ question: Prompt, rules: String) async throws
		-> [FoundFood]
	{
		do {
			let foods = try await within(seconds: 10) {
				try await answer(from: gemini, to: question, rules: rules)
			}
			print("Gemini answered")
			print(foods.map { "\($0.name): \($0.drawing)" })
			return foods
		} catch {
			print("Gemini didn't answer:", error)
			let foods = try await answer(from: apple, to: question, rules: rules)
			print("Apple's model answered")
			return foods
		}
	}

	/// Stops waiting after a while, so the backup can take over.
	private static func within(
		seconds: Double,
		_ work: @escaping () async throws -> [FoundFood]
	) async throws -> [FoundFood] {
		try await withThrowingTaskGroup(of: [FoundFood].self) { group in
			group.addTask { try await work() }
			group.addTask {
				try await Task.sleep(for: .seconds(seconds))
				throw URLError(.timedOut)
			}

			defer { group.cancelAll() }
			return try await group.next() ?? []
		}
	}

	/// Type it
	static func foods(in words: String) async throws -> [FoundFood] {
		try await ask(
			Prompt(words),
			rules: """
				List each food and drink on its own, with how many there are.
				Two eggs on toast is eggs, 2, and toast, 1.
				"""
		)
	}

	/// Snap it. Empty when there's no food in the photo.
	static func foods(in photo: UIImage) async throws -> [FoundFood] {
		guard let image = photo.cgImage else { return [] }

		let question = Prompt {
			"What food and drink is in this photo?"
			Attachment(image)
		}
		let found = try await ask(
			question,
			rules: """
				List each food and drink you see in the photo on its own,
				with how many there are.
				List toppings, sauces and sides too, if you can see them.
				Count everything only once. Don't list a dish and its parts.
				Use the plate, bowl or cutlery to judge how big the portions are.
				Leave out garnishes that hardly have any calories, like herbs.
				Only list what you can see. Don't guess what's hidden.
				If there's no food or drink in the photo, the list is empty.
				"""
		)
		return found.filter { $0.count > 0 && $0.caloriesEach > 0 }
	}

	/// "Estimate this plate" on Snap it. False when there's no food in the photo.
	static func findsFood(in photo: UIImage) async -> Bool {
		// looks for food while the pretend estimate runs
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
